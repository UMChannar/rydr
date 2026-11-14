import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/services/driver_matcher.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';

import '../../ride_fixtures.dart';

class _MockWatch extends Mock implements WatchNearbyDrivers {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockWatch watch;
  late SimulatedDriverDispatch dispatch;
  final ride = RideModel.fromEntity(sampleRide);

  setUpAll(() => registerFallbackValue(const Coordinates(0, 0)));

  setUp(() {
    watch = _MockWatch();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    dispatch = SimulatedDriverDispatch(
      watchNearbyDrivers: watch,
      matcher: const DriverMatcher(),
      logger: logger,
    );
  });

  NearbyDriver driver(String id, RideType type) => NearbyDriver(
    id: id,
    position: ride.pickup.coordinates,
    bearing: 0,
    rideType: type,
  );

  test('an Ok fleet yields the matching driver', () async {
    when(() => watch(any())).thenAnswer(
      (_) => Stream.value(
        Ok([driver('bike', RideType.bike), driver('eco', ride.rideType)]),
      ),
    );
    final picked = await dispatch.pickDriver(ride);
    expect(picked, driver('eco', ride.rideType));
    expect(picked?.position, ride.pickup.coordinates);
  });

  test('an Ok fleet without a match yields null', () async {
    when(() => watch(any())).thenAnswer(
      (_) => Stream.value(Ok([driver('bike', RideType.bike)])),
    );
    expect(await dispatch.pickDriver(ride), isNull);
  });

  test('an Err yields null', () async {
    when(() => watch(any())).thenAnswer(
      (_) => Stream.value(const Err(NetworkFailure())),
    );
    expect(await dispatch.pickDriver(ride), isNull);
  });

  test('a stream error yields null', () async {
    when(() => watch(any())).thenAnswer(
      (_) => Stream.error(StateError('boom')),
    );
    expect(await dispatch.pickDriver(ride), isNull);
  });

  test('a stream that never emits yields null after 3 seconds', () {
    fakeAsync((async) {
      var cancelled = false;
      final controller = StreamController<Result<List<NearbyDriver>>>(
        onCancel: () async {
          cancelled = true;
        },
      );
      when(() => watch(any())).thenAnswer((_) => controller.stream);
      Object? picked = 'unset';
      unawaited(dispatch.pickDriver(ride).then((d) => picked = d));
      async.elapse(const Duration(seconds: 2));
      expect(picked, 'unset');
      async.elapse(const Duration(seconds: 1));
      async.flushMicrotasks();
      expect(picked, isNull);
      expect(cancelled, isTrue);
    });
  });
}
