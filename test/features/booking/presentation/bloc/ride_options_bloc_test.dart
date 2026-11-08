import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/usecases/get_ride_quote.dart';
import 'package:rydr/features/booking/domain/usecases/ride_quote_params.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

class _MockGetRideQuote extends Mock implements GetRideQuote {}

FareBreakdown _fare(int total) => FareBreakdown(
  baseFare: 0,
  distanceCharge: 0,
  timeCharge: 0,
  subtotal: total,
  minimumApplied: false,
  fare: total,
  discount: 0,
  total: total,
);

RideQuote _quote(int distance) => RideQuote(
  route: TripRoute(
    distanceMeters: distance,
    durationSeconds: 600,
    points: const [Coordinates(33.7, 73.05), Coordinates(33.75, 73.1)],
  ),
  options: [
    for (final type in RideType.values)
      RideOption(
        type: type,
        fare: _fare(10000 * (type.index + 1)),
        pickupEta: const Duration(minutes: 3),
      ),
  ],
  quotedAt: DateTime.utc(2026, 11, 8, 12),
);

void main() {
  const pickup = Coordinates(33.7, 73.05);
  const dropoff = Coordinates(33.75, 73.1);
  const otherDropoff = Coordinates(33.8, 73.2);
  final nearPickup = GeoMath.offset(pickup, 150, 90);
  final farPickup = GeoMath.offset(pickup, 250, 90);

  late _MockGetRideQuote getQuote;

  RideOptionsTripChanged trip({
    Coordinates? from = pickup,
    Coordinates? to = dropoff,
    bool gps = true,
  }) =>
      RideOptionsTripChanged(pickup: from, dropoff: to, pickupFollowsGps: gps);

  setUpAll(() {
    registerFallbackValue(
      const RideQuoteParams(pickup: pickup, dropoff: dropoff),
    );
  });

  setUp(() {
    getQuote = _MockGetRideQuote();
    when(() => getQuote(any())).thenAnswer((_) async => Ok(_quote(6400)));
  });

  RideOptionsBloc build() => RideOptionsBloc(getQuote);

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a trip goes loading then success with the quote',
    build: build,
    act: (bloc) => bloc.add(trip()),
    expect: () => [
      const RideOptionsState(status: RideOptionsStatus.loading),
      RideOptionsState(status: RideOptionsStatus.success, quote: _quote(6400)),
    ],
    verify: (_) => verify(
      () => getQuote(const RideQuoteParams(pickup: pickup, dropoff: dropoff)),
    ).called(1),
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'no quote becomes empty',
    setUp: () =>
        when(() => getQuote(any())).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (bloc) => bloc.add(trip()),
    expect: () => [
      const RideOptionsState(status: RideOptionsStatus.loading),
      const RideOptionsState(
        status: RideOptionsStatus.empty,
        emptyReason: RideOptionsEmptyReason.noRoute,
      ),
    ],
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a too-close trip is empty with the tooClose reason and costs no request',
    build: build,
    act: (bloc) => bloc.add(trip(to: GeoMath.offset(pickup, 50, 90))),
    expect: () => [
      const RideOptionsState(
        status: RideOptionsStatus.empty,
        emptyReason: RideOptionsEmptyReason.tooClose,
      ),
    ],
    verify: (_) => verifyNever(() => getQuote(any())),
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a too-close trip quotes once the drop-off moves away',
    build: build,
    act: (bloc) async {
      bloc.add(trip(to: GeoMath.offset(pickup, 50, 90)));
      await Future<void>.delayed(Duration.zero);
      bloc.add(trip());
    },
    expect: () => [
      const RideOptionsState(
        status: RideOptionsStatus.empty,
        emptyReason: RideOptionsEmptyReason.tooClose,
      ),
      const RideOptionsState(status: RideOptionsStatus.loading),
      RideOptionsState(status: RideOptionsStatus.success, quote: _quote(6400)),
    ],
    verify: (_) => verify(() => getQuote(any())).called(1),
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a use case that throws becomes an unexpected failure and is reported',
    setUp: () => when(() => getQuote(any())).thenThrow(StateError('boom')),
    build: build,
    act: (bloc) => bloc.add(trip()),
    expect: () => [
      const RideOptionsState(status: RideOptionsStatus.loading),
      const RideOptionsState(
        status: RideOptionsStatus.failure,
        failure: UnexpectedFailure(),
      ),
    ],
    errors: () => [isA<StateError>()],
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a failure is kept and retry quotes again',
    setUp: () {
      var calls = 0;
      when(() => getQuote(any())).thenAnswer(
        (_) async =>
            ++calls == 1 ? const Err(NetworkFailure()) : Ok(_quote(6400)),
      );
    },
    build: build,
    act: (bloc) async {
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RideOptionsRetried());
    },
    expect: () => [
      const RideOptionsState(status: RideOptionsStatus.loading),
      const RideOptionsState(
        status: RideOptionsStatus.failure,
        failure: NetworkFailure(),
      ),
      const RideOptionsState(status: RideOptionsStatus.loading),
      RideOptionsState(status: RideOptionsStatus.success, quote: _quote(6400)),
    ],
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'retry without a trip does nothing',
    build: build,
    act: (bloc) => bloc.add(const RideOptionsRetried()),
    expect: () => <RideOptionsState>[],
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'selecting a type keeps the quote',
    build: build,
    act: (bloc) async {
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RideOptionsTypeSelected(RideType.comfort));
    },
    skip: 2,
    expect: () => [
      RideOptionsState(
        status: RideOptionsStatus.success,
        quote: _quote(6400),
        selectedType: RideType.comfort,
      ),
    ],
    verify: (bloc) {
      expect(bloc.state.selectedOption?.type, RideType.comfort);
      expect(bloc.state.selectedArrival, isNotNull);
    },
  );

  group('refetch rule', () {
    blocTest<RideOptionsBloc, RideOptionsState>(
      'a GPS pickup that moved under 200 m does not requote',
      build: build,
      act: (bloc) async {
        bloc.add(trip());
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(from: nearPickup));
      },
      expect: () => [
        const RideOptionsState(status: RideOptionsStatus.loading),
        RideOptionsState(
          status: RideOptionsStatus.success,
          quote: _quote(6400),
        ),
      ],
      verify: (_) => verify(() => getQuote(any())).called(1),
    );

    blocTest<RideOptionsBloc, RideOptionsState>(
      'a GPS pickup that moved 200 m or more requotes',
      build: build,
      act: (bloc) async {
        bloc.add(trip());
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(from: farPickup));
      },
      verify: (_) => verify(() => getQuote(any())).called(2),
    );

    blocTest<RideOptionsBloc, RideOptionsState>(
      'the distance counts from the last quoted pickup, not the last fix',
      build: build,
      act: (bloc) async {
        bloc.add(trip());
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(from: nearPickup));
        bloc.add(trip(from: GeoMath.offset(pickup, 220, 90)));
      },
      verify: (_) => verify(() => getQuote(any())).called(2),
    );

    blocTest<RideOptionsBloc, RideOptionsState>(
      'a new drop-off requotes',
      build: build,
      act: (bloc) async {
        bloc.add(trip());
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(to: otherDropoff));
      },
      verify: (_) => verify(() => getQuote(any())).called(2),
    );

    blocTest<RideOptionsBloc, RideOptionsState>(
      'switching from GPS to a chosen pickup requotes',
      build: build,
      act: (bloc) async {
        bloc.add(trip());
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(gps: false));
      },
      verify: (_) => verify(() => getQuote(any())).called(2),
    );

    blocTest<RideOptionsBloc, RideOptionsState>(
      'any move of a chosen pickup requotes, an identical one does not',
      build: build,
      act: (bloc) async {
        bloc.add(trip(gps: false));
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(gps: false));
        await Future<void>.delayed(Duration.zero);
        bloc.add(trip(from: nearPickup, gps: false));
      },
      verify: (_) => verify(() => getQuote(any())).called(2),
    );

    test('a sub-threshold fix does not cancel a quote in flight', () async {
      final gate = Completer<Result<RideQuote?>>();
      when(() => getQuote(any())).thenAnswer((_) => gate.future);
      final bloc = build();
      addTearDown(bloc.close);

      bloc
        ..add(trip())
        ..add(trip(from: nearPickup));
      await Future<void>.delayed(Duration.zero);
      gate.complete(Ok(_quote(6400)));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.status, RideOptionsStatus.success);
      verify(() => getQuote(any())).called(1);
    });
  });

  group('refreshing', () {
    test('a GPS move of 200 m keeps the old quote while loading', () async {
      final gate = Completer<Result<RideQuote?>>();
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      when(() => getQuote(any())).thenAnswer((_) => gate.future);
      final states = <RideOptionsState>[];
      final sub = bloc.stream.listen(states.add);
      addTearDown(sub.cancel);

      bloc.add(trip(from: farPickup));
      await Future<void>.delayed(Duration.zero);

      expect(states.single.status, RideOptionsStatus.loading);
      expect(states.single.quote, _quote(6400));
      expect(states.single.isRefreshing, isTrue);

      gate.complete(Ok(_quote(7000)));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.status, RideOptionsStatus.success);
      expect(bloc.state.quote?.route.distanceMeters, 7000);
      expect(bloc.state.isRefreshing, isFalse);
    });

    test('a new drop-off drops the old quote while loading', () async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      when(() => getQuote(any())).thenAnswer(
        (_) => Completer<Result<RideQuote?>>().future,
      );

      bloc.add(trip(to: otherDropoff));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.status, RideOptionsStatus.loading);
      expect(bloc.state.quote, isNull);
      expect(bloc.state.isRefreshing, isFalse);
    });

    test('a failure during a refresh clears the quote', () async {
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      when(() => getQuote(any())).thenAnswer(
        (_) async => const Err(NetworkFailure()),
      );

      bloc.add(trip(from: farPickup));
      await Future<void>.delayed(Duration.zero);

      expect(bloc.state.status, RideOptionsStatus.failure);
      expect(bloc.state.quote, isNull);
    });
  });

  test('a stale request that throws is ignored', () async {
    final gate = Completer<Result<RideQuote?>>();
    var calls = 0;
    when(() => getQuote(any())).thenAnswer((_) {
      if (++calls == 1) return gate.future;
      return Future.value(Ok(_quote(9000)));
    });
    final errors = <Object>[];
    final bloc = build();
    addTearDown(bloc.close);
    await runZonedGuarded(() async {
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      bloc.add(trip(to: otherDropoff));
      await Future<void>.delayed(Duration.zero);
      gate.completeError(StateError('late'));
      await Future<void>.delayed(Duration.zero);
    }, (e, _) => errors.add(e));

    expect(bloc.state.status, RideOptionsStatus.success);
    expect(bloc.state.quote?.route.distanceMeters, 9000);
    // restartable() cancels the superseded handler, so its late error is
    // dropped rather than reported or turned into a failure state.
    expect(errors, isEmpty);
  });

  test('a stale answer is dropped when the drop-off changed', () async {
    final gates = <Completer<Result<RideQuote?>>>[];
    when(() => getQuote(any())).thenAnswer((_) {
      final gate = Completer<Result<RideQuote?>>();
      gates.add(gate);
      return gate.future;
    });
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(trip());
    await Future<void>.delayed(Duration.zero);
    bloc.add(trip(to: otherDropoff));
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(2));

    gates[1].complete(Ok(_quote(9000)));
    await Future<void>.delayed(Duration.zero);
    gates[0].complete(Ok(_quote(1111)));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state.status, RideOptionsStatus.success);
    expect(bloc.state.quote?.route.distanceMeters, 9000);
  });

  test('an answer after the trip was cleared is dropped', () async {
    final gate = Completer<Result<RideQuote?>>();
    when(() => getQuote(any())).thenAnswer((_) => gate.future);
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(trip());
    await Future<void>.delayed(Duration.zero);
    bloc.add(trip(to: null));
    await Future<void>.delayed(Duration.zero);
    gate.complete(Ok(_quote(6400)));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, const RideOptionsState());
  });

  blocTest<RideOptionsBloc, RideOptionsState>(
    'clearing the drop-off resets to initial and back to Economy',
    build: build,
    act: (bloc) async {
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const RideOptionsTypeSelected(RideType.bike));
      bloc.add(trip(to: null));
    },
    skip: 3,
    expect: () => [const RideOptionsState()],
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'no pickup is initial but keeps the selection',
    build: build,
    act: (bloc) async {
      bloc.add(const RideOptionsTypeSelected(RideType.comfort));
      bloc.add(trip(from: null));
    },
    expect: () => [
      const RideOptionsState(selectedType: RideType.comfort),
    ],
    verify: (_) => verifyNever(() => getQuote(any())),
  );

  blocTest<RideOptionsBloc, RideOptionsState>(
    'a new drop-off keeps the selected type',
    build: build,
    act: (bloc) async {
      bloc.add(const RideOptionsTypeSelected(RideType.bike));
      bloc.add(trip());
      await Future<void>.delayed(Duration.zero);
      bloc.add(trip(to: otherDropoff));
    },
    verify: (bloc) => expect(bloc.state.selectedType, RideType.bike),
  );
}
