import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/services/location_publish_throttle.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';

import '../../../../helpers/fake_clock.dart';
import '../../driver_fixtures.dart';

class _MockCheck extends Mock implements CheckLocationAvailability {}

class _MockRequest extends Mock implements RequestLocationPermission {}

class _MockWatch extends Mock implements WatchCurrentPosition {}

class _MockSettings extends Mock implements OpenLocationSettings {}

class _MockGoOnline extends Mock implements GoOnline {}

class _MockPublish extends Mock implements PublishDriverLocation {}

class _MockGoOffline extends Mock implements GoOffline {}

void main() {
  const origin = Coordinates(33.7, 73.05);
  final near = GeoMath.offset(origin, 50, 90);
  final far = GeoMath.offset(origin, 100, 90);
  const request = DriverOnlineRequested(sampleDriverId, RideType.economy);

  late _MockCheck check;
  late _MockRequest requestPermission;
  late _MockWatch watch;
  late _MockSettings settings;
  late _MockGoOnline goOnline;
  late _MockPublish publish;
  late _MockGoOffline goOffline;
  late FakeClock clock;
  late StreamController<Result<Coordinates>> positions;

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(sampleDriverLocation);
    registerFallbackValue(LocationSettingsTarget.app);
  });

  setUp(() {
    check = _MockCheck();
    requestPermission = _MockRequest();
    watch = _MockWatch();
    settings = _MockSettings();
    goOnline = _MockGoOnline();
    publish = _MockPublish();
    goOffline = _MockGoOffline();
    clock = FakeClock();
    positions = StreamController<Result<Coordinates>>();
    addTearDown(() => unawaited(positions.close()));
    when(
      () => check(any()),
    ).thenAnswer((_) async => const Ok(LocationAvailability.granted));
    when(() => watch(any())).thenAnswer((_) => positions.stream);
    when(() => goOnline(any())).thenAnswer((_) async => const Ok<void>(null));
    when(() => publish(any())).thenAnswer((_) async => const Ok<void>(null));
    when(() => goOffline(any())).thenAnswer((_) async => const Ok<void>(null));
  });

  DriverAvailabilityBloc build() => DriverAvailabilityBloc(
    check,
    requestPermission,
    watch,
    settings,
    goOnline,
    publish,
    goOffline,
    const LocationPublishThrottle(),
    clock,
  );

  DriverAvailabilityState state(
    DriverAvailabilityStatus status, {
    Coordinates? position,
    DriverLocationProblem? problem,
    Failure? failure,
  }) => DriverAvailabilityState(
    status: status,
    driverId: sampleDriverId,
    rideType: RideType.economy,
    position: position,
    locationProblem: problem,
    failure: failure,
  );

  Future<void> goOnlineWithFix(DriverAvailabilityBloc bloc) async {
    bloc.add(request);
    await pumpEventQueue();
    positions.add(const Ok(origin));
    await pumpEventQueue();
  }

  Future<void> fix(Coordinates at, {Duration after = Duration.zero}) async {
    clock.advance(after);
    positions.add(Ok(at));
    await pumpEventQueue();
  }

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'goes online at the first fix',
    build: build,
    act: goOnlineWithFix,
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.online, position: origin),
    ],
    verify: (_) {
      final location =
          verify(() => goOnline(captureAny())).captured.single
              as DriverLocation;
      expect(location.position, origin);
      expect(location.driverId, sampleDriverId);
      expect(location.rideType, RideType.economy);
      verifyNever(() => publish(any()));
    },
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'asks for permission when it is denied, then goes online',
    build: () {
      when(
        () => check(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.denied));
      when(
        () => requestPermission(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.granted));
      return build();
    },
    act: goOnlineWithFix,
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.online, position: origin),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'stays offline when permission is denied',
    build: () {
      when(
        () => check(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.denied));
      when(
        () => requestPermission(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.denied));
      return build();
    },
    act: (bloc) => bloc.add(request),
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(
        DriverAvailabilityStatus.offline,
        problem: DriverLocationProblem.permissionDenied,
      ),
    ],
    verify: (_) => verifyNever(() => goOnline(any())),
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'reports blocked permission without asking again',
    build: () {
      when(
        () => check(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.deniedForever));
      return build();
    },
    act: (bloc) => bloc.add(request),
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(
        DriverAvailabilityStatus.offline,
        problem: DriverLocationProblem.permissionBlocked,
      ),
    ],
    verify: (_) => verifyNever(() => requestPermission(any())),
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'stays offline when location services are off',
    build: () {
      when(
        () => check(any()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.serviceDisabled));
      return build();
    },
    act: (bloc) => bloc.add(request),
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(
        DriverAvailabilityStatus.offline,
        problem: DriverLocationProblem.servicesOff,
      ),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'stays offline when the availability check fails',
    build: () {
      when(
        () => check(any()),
      ).thenAnswer((_) async => const Err(UnexpectedFailure()));
      return build();
    },
    act: (bloc) => bloc.add(request),
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(
        DriverAvailabilityStatus.offline,
        failure: const UnexpectedFailure(),
      ),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'stays offline when the first fix is an error',
    build: build,
    act: (bloc) async {
      bloc.add(request);
      await pumpEventQueue();
      positions.add(const Err(UnexpectedFailure()));
    },
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(
        DriverAvailabilityStatus.offline,
        failure: const UnexpectedFailure(),
      ),
    ],
    verify: (_) => verifyNever(() => goOnline(any())),
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'stays offline when the go online write fails',
    build: () {
      when(
        () => goOnline(any()),
      ).thenAnswer((_) async => const Err(ServerFailure()));
      return build();
    },
    act: goOnlineWithFix,
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.offline, failure: const ServerFailure()),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'publishes only when 5 s and 20 m have passed since the last write',
    build: build,
    act: (bloc) async {
      await goOnlineWithFix(bloc);
      await fix(near, after: const Duration(seconds: 4));
      await fix(near, after: const Duration(seconds: 2));
      await fix(
        GeoMath.offset(near, 5, 90),
        after: const Duration(seconds: 10),
      );
      await fix(far, after: const Duration(seconds: 10));
    },
    verify: (_) {
      final published = verify(() => publish(captureAny())).captured
          .cast<DriverLocation>();
      expect(published.map((l) => l.position), [near, far]);
      expect(published.first.bearing, closeTo(90, 0.5));
    },
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'going offline stops publishing',
    build: build,
    act: (bloc) async {
      await goOnlineWithFix(bloc);
      bloc.add(const DriverOfflineRequested());
      await pumpEventQueue();
      await fix(near, after: const Duration(seconds: 10));
    },
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.online, position: origin),
      state(DriverAvailabilityStatus.goingOffline, position: origin),
      state(DriverAvailabilityStatus.offline),
    ],
    verify: (_) {
      verify(() => goOffline(sampleDriverId)).called(1);
      verifyNever(() => publish(any()));
    },
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'a failed go offline write is reported',
    build: () {
      when(
        () => goOffline(any()),
      ).thenAnswer((_) async => const Err(ServerFailure()));
      return build();
    },
    act: (bloc) async {
      await goOnlineWithFix(bloc);
      bloc.add(const DriverOfflineRequested());
    },
    skip: 3,
    expect: () => [
      state(DriverAvailabilityStatus.offline, failure: const ServerFailure()),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'a failed publish keeps the driver online',
    build: () {
      when(
        () => publish(any()),
      ).thenAnswer((_) async => const Err(ServerFailure()));
      return build();
    },
    act: (bloc) async {
      await goOnlineWithFix(bloc);
      await fix(near, after: const Duration(seconds: 10));
    },
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.online, position: origin),
      state(DriverAvailabilityStatus.online, position: near),
    ],
    verify: (_) => verify(() => publish(any())).called(1),
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'a position error keeps the driver online',
    build: build,
    act: (bloc) async {
      await goOnlineWithFix(bloc);
      positions.add(const Err(UnexpectedFailure()));
      await pumpEventQueue();
      await fix(far, after: const Duration(seconds: 10));
    },
    expect: () => [
      state(DriverAvailabilityStatus.goingOnline),
      state(DriverAvailabilityStatus.online, position: origin),
      state(DriverAvailabilityStatus.online, position: far),
    ],
    verify: (_) {
      final published = verify(() => publish(captureAny())).captured
          .cast<DriverLocation>();
      expect(published.map((l) => l.position), [far]);
    },
  );

  group('first fix timeout', () {
    const noFix = UnexpectedFailure("Couldn't get your location. Try again.");

    test('still going online just before 15 s', () {
      fakeAsync((async) {
        final bloc = build()..add(request);
        async.elapse(const Duration(milliseconds: 14900));
        expect(bloc.state.status, DriverAvailabilityStatus.goingOnline);
        expect(positions.hasListener, isTrue);
        unawaited(bloc.close());
        async.elapse(const Duration(seconds: 1));
      });
    });

    test('goes offline with a failure and releases the stream at 15 s', () {
      fakeAsync((async) {
        final bloc = build()..add(request);
        async.elapse(const Duration(seconds: 15));
        expect(bloc.state.status, DriverAvailabilityStatus.offline);
        expect(bloc.state.failure, noFix);
        expect(positions.hasListener, isFalse);
        verifyNever(() => goOnline(any()));
        unawaited(bloc.close());
        async.flushMicrotasks();
      });
    });
  });

  group('in-flight go online', () {
    late Completer<Result<void>> write;
    late List<String> log;

    setUp(() {
      write = Completer<Result<void>>();
      log = [];
      when(() => goOnline(any())).thenAnswer((_) {
        log.add('online');
        return write.future;
      });
      when(() => goOffline(any())).thenAnswer((_) async {
        log.add('offline');
        return const Ok<void>(null);
      });
    });

    test('closing undoes the write once and releases the stream', () async {
      final bloc = build();
      await goOnlineWithFix(bloc);
      await bloc.close();
      write.complete(const Ok<void>(null));
      await pumpEventQueue();
      expect(log, ['online', 'offline']);
      expect(positions.hasListener, isFalse);
    });

    test(
      'going offline undoes the write once and releases the stream',
      () async {
        final bloc = build();
        await goOnlineWithFix(bloc);
        bloc.add(const DriverOfflineRequested());
        await pumpEventQueue();
        write.complete(const Ok<void>(null));
        await pumpEventQueue();
        // One from the offline request, one undo of the late write.
        expect(log, ['online', 'offline', 'offline']);
        expect(bloc.state.status, DriverAvailabilityStatus.offline);
        expect(positions.hasListener, isFalse);
        await bloc.close();
      },
    );

    test('a second online request is not undone by the first', () async {
      final feed = StreamController<Result<Coordinates>>.broadcast();
      addTearDown(() => unawaited(feed.close()));
      when(() => watch(any())).thenAnswer((_) => feed.stream);
      final bloc = build();
      bloc.add(request);
      await pumpEventQueue();
      feed.add(const Ok(origin));
      await pumpEventQueue();
      expect(log, ['online']);

      when(() => goOnline(any())).thenAnswer((_) async {
        log.add('online');
        return const Ok<void>(null);
      });
      bloc.add(request);
      await pumpEventQueue();
      feed.add(const Ok(origin));
      await pumpEventQueue();
      expect(bloc.state.status, DriverAvailabilityStatus.online);

      write.complete(const Ok<void>(null));
      await pumpEventQueue();
      expect(log, ['online', 'online']);
      expect(bloc.state.status, DriverAvailabilityStatus.online);
      await bloc.close();
    });
  });

  test('closing while online sends the driver offline', () async {
    final bloc = build();
    await goOnlineWithFix(bloc);
    await bloc.close();
    verify(() => goOffline(sampleDriverId)).called(1);
  });

  test('closing while offline does not write', () async {
    await build().close();
    verifyNever(() => goOffline(any()));
  });

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'a settings screen that cannot open is reported',
    build: () {
      when(
        () => settings(any()),
      ).thenAnswer((_) async => const Ok(false));
      return build();
    },
    act: (bloc) => bloc.add(
      const DriverLocationSettingsRequested(LocationSettingsTarget.app),
    ),
    expect: () => [
      const DriverAvailabilityState(),
      const DriverAvailabilityState(failure: UnexpectedFailure()),
    ],
  );

  blocTest<DriverAvailabilityBloc, DriverAvailabilityState>(
    'opening settings leaves the state alone when it works',
    build: () {
      when(() => settings(any())).thenAnswer((_) async => const Ok(true));
      return build();
    },
    act: (bloc) => bloc.add(
      const DriverLocationSettingsRequested(LocationSettingsTarget.device),
    ),
    expect: () => [const DriverAvailabilityState()],
    verify: (_) =>
        verify(() => settings(LocationSettingsTarget.device)).called(1),
  );
}
