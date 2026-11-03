import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_state.dart';

import '../../booking_fixtures.dart';

class _MockReverse extends Mock implements ReverseGeocode {}

void main() {
  late _MockReverse reverse;
  const settle = Duration(milliseconds: 20);
  const wait = Duration(milliseconds: 100);
  const a = Coordinates(33.7, 73.05);
  const b = Coordinates(33.71, 73.06);

  setUpAll(() => registerFallbackValue(a));

  setUp(() {
    reverse = _MockReverse();
    when(() => reverse(any())).thenAnswer((_) async => const Ok(centaurus));
  });

  PickOnMapBloc build() => PickOnMapBloc(reverse, settle: settle);

  blocTest<PickOnMapBloc, PickOnMapState>(
    'moving, then loading, then success',
    build: build,
    act: (bloc) => bloc.add(const PickOnMapCenterChanged(a)),
    wait: wait,
    expect: () => [
      const PickOnMapState(status: PickOnMapStatus.moving, center: a),
      const PickOnMapState(status: PickOnMapStatus.loading, center: a),
      const PickOnMapState(
        status: PickOnMapStatus.success,
        center: a,
        place: centaurus,
      ),
    ],
  );

  blocTest<PickOnMapBloc, PickOnMapState>(
    'rapid moves look up only the last point',
    build: build,
    act: (bloc) {
      bloc
        ..add(const PickOnMapCenterChanged(a))
        ..add(const PickOnMapCenterChanged(b));
    },
    wait: wait,
    verify: (bloc) {
      verify(() => reverse(b)).called(1);
      verifyNever(() => reverse(a));
      expect(bloc.state.center, b);
      expect(bloc.state.status, PickOnMapStatus.success);
    },
  );

  blocTest<PickOnMapBloc, PickOnMapState>(
    'a failure keeps the point and Retry looks it up again',
    setUp: () {
      var calls = 0;
      when(() => reverse(any())).thenAnswer(
        (_) async =>
            ++calls == 1 ? const Err(NetworkFailure()) : const Ok(centaurus),
      );
    },
    build: build,
    act: (bloc) async {
      bloc.add(const PickOnMapCenterChanged(a));
      await Future<void>.delayed(wait);
      bloc.add(const PickOnMapRetried());
    },
    wait: wait,
    expect: () => [
      const PickOnMapState(status: PickOnMapStatus.moving, center: a),
      const PickOnMapState(status: PickOnMapStatus.loading, center: a),
      const PickOnMapState(
        status: PickOnMapStatus.failure,
        center: a,
        failure: NetworkFailure(),
      ),
      const PickOnMapState(status: PickOnMapStatus.loading, center: a),
      const PickOnMapState(
        status: PickOnMapStatus.success,
        center: a,
        place: centaurus,
      ),
    ],
  );

  blocTest<PickOnMapBloc, PickOnMapState>(
    'Retry without a point does nothing',
    build: build,
    act: (bloc) => bloc.add(const PickOnMapRetried()),
    expect: () => <PickOnMapState>[],
  );

  group('PickOnMapState', () {
    test('cannot confirm without a point or while moving', () {
      expect(const PickOnMapState().canConfirm, isFalse);
      expect(
        const PickOnMapState(
          status: PickOnMapStatus.moving,
          center: a,
        ).canConfirm,
        isFalse,
      );
      expect(
        const PickOnMapState(
          status: PickOnMapStatus.loading,
          center: a,
        ).canConfirm,
        isTrue,
      );
    });

    test('placeForConfirm uses the address but the pin position', () {
      const state = PickOnMapState(
        status: PickOnMapStatus.success,
        center: b,
        place: centaurus,
      );

      final place = state.placeForConfirm('Pinned location');

      expect(place.name, centaurus.name);
      expect(place.address, centaurus.address);
      expect(place.coordinates, b);
      expect(place.id, Place.geoId(b));
    });

    test('placeForConfirm falls back to the given name', () {
      const state = PickOnMapState(
        status: PickOnMapStatus.failure,
        center: a,
        failure: NetworkFailure(),
      );

      final place = state.placeForConfirm('Pinned location');

      expect(place.name, 'Pinned location');
      expect(place.address, isEmpty);
      expect(place.coordinates, a);
    });
  });

  test('a slow retry for an old pin cannot overwrite the new pin', () async {
    final gate = Completer<Result<Place>>();
    var callsForA = 0;
    when(() => reverse(any())).thenAnswer((invocation) {
      if (invocation.positionalArguments.single == b) {
        return Future.value(const Ok(faisalMosque));
      }
      return ++callsForA == 1
          ? Future.value(const Err(NetworkFailure()))
          : gate.future;
    });
    final bloc = build();
    addTearDown(bloc.close);

    bloc.add(const PickOnMapCenterChanged(a));
    await Future<void>.delayed(wait);
    bloc.add(const PickOnMapRetried());
    await Future<void>.delayed(const Duration(milliseconds: 5));
    bloc.add(const PickOnMapCenterChanged(b));
    await Future<void>.delayed(wait);
    gate.complete(const Ok(centaurus));
    await Future<void>.delayed(const Duration(milliseconds: 5));

    expect(bloc.state.center, b);
    expect(bloc.state.status, PickOnMapStatus.success);
    final confirmed = bloc.state.placeForConfirm('Pinned');
    expect(confirmed.coordinates, b);
    expect(confirmed.name, faisalMosque.name);
  });
}
