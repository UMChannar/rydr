import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/usecases/add_recent_place.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/domain/usecases/save_place.dart';
import 'package:rydr/features/booking/domain/usecases/save_place_params.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';

import '../../booking_fixtures.dart';

class _MockReverse extends Mock implements ReverseGeocode {}

class _MockSave extends Mock implements SavePlace {}

class _MockAddRecent extends Mock implements AddRecentPlace {}

const _resolving = PickupAddressStatus.resolving;
const _resolved = PickupAddressStatus.resolved;
const _failed = PickupAddressStatus.failed;

Place _current(Coordinates at, {Place? address}) => Place(
  id: BookingBloc.currentPlaceId,
  name: address?.name ?? '',
  address: address?.address ?? '',
  coordinates: at,
);

void main() {
  late _MockReverse reverse;
  late _MockSave save;
  late _MockAddRecent addRecent;

  const here = Coordinates(33.7, 73.05);
  final near = GeoMath.offset(here, 50, 90);
  final far = GeoMath.offset(here, 150, 90);

  setUpAll(() {
    registerFallbackValue(here);
    registerFallbackValue(centaurus);
    registerFallbackValue(
      const SavePlaceParams(kind: SavedPlaceKind.home, place: centaurus),
    );
  });

  setUp(() {
    reverse = _MockReverse();
    save = _MockSave();
    addRecent = _MockAddRecent();
    when(() => reverse(any())).thenAnswer((_) async => const Ok(centaurus));
    when(() => save(any())).thenAnswer((_) async => const Ok(null));
    when(() => addRecent(any())).thenAnswer((_) async => const Ok(null));
  });

  BookingBloc build() => BookingBloc(reverse, save, addRecent);

  blocTest<BookingBloc, BookingState>(
    'the first fix sets the pickup, then names it',
    build: build,
    act: (bloc) => bloc.add(const BookingCurrentPositionChanged(here)),
    expect: () => [
      const BookingState(currentPosition: here),
      BookingState(
        currentPosition: here,
        pickup: _current(here),
        pickupAddressStatus: _resolving,
      ),
      BookingState(
        currentPosition: here,
        pickup: _current(here, address: centaurus),
        pickupAddressStatus: _resolved,
      ),
    ],
  );

  blocTest<BookingBloc, BookingState>(
    'a move under 100 m follows GPS without a new lookup',
    build: build,
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(BookingCurrentPositionChanged(near));
    },
    verify: (bloc) {
      verify(() => reverse(any())).called(1);
      expect(bloc.state.pickup?.coordinates, near);
      expect(bloc.state.pickup?.name, centaurus.name);
    },
  );

  blocTest<BookingBloc, BookingState>(
    'a move of 100 m or more looks the address up again',
    build: build,
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(BookingCurrentPositionChanged(far));
    },
    verify: (bloc) {
      verify(() => reverse(any())).called(2);
      expect(bloc.state.pickup?.coordinates, far);
    },
  );

  blocTest<BookingBloc, BookingState>(
    'a failed lookup keeps the unresolved pickup and marks it failed',
    setUp: () => when(
      () => reverse(any()),
    ).thenAnswer((_) async => const Err(NetworkFailure())),
    build: build,
    act: (bloc) => bloc.add(const BookingCurrentPositionChanged(here)),
    expect: () => [
      const BookingState(currentPosition: here),
      BookingState(
        currentPosition: here,
        pickup: _current(here),
        pickupAddressStatus: _resolving,
      ),
      BookingState(
        currentPosition: here,
        pickup: _current(here),
        pickupAddressStatus: _failed,
      ),
    ],
  );

  blocTest<BookingBloc, BookingState>(
    'a chosen pickup is no longer resolving',
    build: () {
      final slow = Completer<Result<Place>>();
      when(() => reverse(any())).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Ok(centaurus)));
      return build();
    },
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(const BookingPlaceChosen(PlaceTarget.pickup, faisalMosque));
      await pumpEventQueue();
    },
    verify: (bloc) {
      expect(bloc.state.pickupAddressStatus, PickupAddressStatus.idle);
    },
  );

  blocTest<BookingBloc, BookingState>(
    'a chosen pickup stops following GPS',
    build: build,
    act: (bloc) async {
      bloc.add(const BookingPlaceChosen(PlaceTarget.pickup, faisalMosque));
      await pumpEventQueue();
      bloc.add(const BookingCurrentPositionChanged(here));
    },
    expect: () => [
      const BookingState(
        pickup: faisalMosque,
        pickupSource: PickupSource.chosen,
      ),
      const BookingState(
        currentPosition: here,
        pickup: faisalMosque,
        pickupSource: PickupSource.chosen,
      ),
    ],
    verify: (_) => verifyNever(() => reverse(any())),
  );

  blocTest<BookingBloc, BookingState>(
    'a lookup that answers after a manual pickup is ignored',
    build: () {
      final slow = Completer<Result<Place>>();
      when(() => reverse(any())).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(const Ok(centaurus)));
      return build();
    },
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(const BookingPlaceChosen(PlaceTarget.pickup, faisalMosque));
      await pumpEventQueue();
    },
    verify: (bloc) {
      expect(bloc.state.pickup, faisalMosque);
      expect(bloc.state.pickupSource, PickupSource.chosen);
    },
  );

  blocTest<BookingBloc, BookingState>(
    'choosing a drop-off sets it and adds a recent',
    build: build,
    act: (bloc) =>
        bloc.add(const BookingPlaceChosen(PlaceTarget.dropoff, centaurus)),
    expect: () => [const BookingState(dropoff: centaurus)],
    verify: (_) => verify(() => addRecent(centaurus)).called(1),
  );

  blocTest<BookingBloc, BookingState>(
    'a recent that cannot be saved does not disturb the trip',
    setUp: () => when(
      () => addRecent(any()),
    ).thenAnswer((_) async => const Err(CacheFailure())),
    build: build,
    act: (bloc) =>
        bloc.add(const BookingPlaceChosen(PlaceTarget.dropoff, centaurus)),
    expect: () => [const BookingState(dropoff: centaurus)],
  );

  blocTest<BookingBloc, BookingState>(
    'choosing Home saves it and leaves the trip alone',
    build: build,
    act: (bloc) =>
        bloc.add(const BookingPlaceChosen(PlaceTarget.home, centaurus)),
    expect: () => <BookingState>[],
    verify: (_) {
      verify(
        () => save(
          const SavePlaceParams(kind: SavedPlaceKind.home, place: centaurus),
        ),
      ).called(1);
      verifyNever(() => addRecent(any()));
    },
  );

  blocTest<BookingBloc, BookingState>(
    'choosing Work saves it, and a failure reaches the state',
    setUp: () => when(
      () => save(any()),
    ).thenAnswer((_) async => const Err(CacheFailure())),
    build: build,
    act: (bloc) =>
        bloc.add(const BookingPlaceChosen(PlaceTarget.work, centaurus)),
    expect: () => [const BookingState(failure: CacheFailure())],
    verify: (_) => verify(
      () => save(
        const SavePlaceParams(kind: SavedPlaceKind.work, place: centaurus),
      ),
    ).called(1),
  );

  blocTest<BookingBloc, BookingState>(
    'reset follows GPS again and reuses the known address nearby',
    build: build,
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(const BookingPlaceChosen(PlaceTarget.pickup, faisalMosque));
      await pumpEventQueue();
      bloc.add(const BookingPickupReset());
    },
    verify: (bloc) {
      expect(bloc.state.pickupSource, PickupSource.currentLocation);
      expect(bloc.state.pickup, _current(here, address: centaurus));
      verify(() => reverse(any())).called(1);
    },
  );

  blocTest<BookingBloc, BookingState>(
    'reset without a fix clears the pickup',
    build: build,
    seed: () => const BookingState(
      pickup: faisalMosque,
      pickupSource: PickupSource.chosen,
    ),
    act: (bloc) => bloc.add(const BookingPickupReset()),
    expect: () => [const BookingState()],
  );

  blocTest<BookingBloc, BookingState>(
    'cleared drops the drop-off and returns the pickup to GPS',
    build: build,
    act: (bloc) async {
      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(const BookingPlaceChosen(PlaceTarget.pickup, faisalMosque));
      bloc.add(const BookingPlaceChosen(PlaceTarget.dropoff, centaurus));
      await pumpEventQueue();
      bloc.add(const BookingCleared());
    },
    verify: (bloc) {
      expect(bloc.state.dropoff, isNull);
      expect(bloc.state.pickupSource, PickupSource.currentLocation);
      expect(bloc.state.pickup?.id, BookingBloc.currentPlaceId);
    },
  );

  group('pickup address lookups', () {
    test(
      'a fix within 100 m of a pending lookup does not start another',
      () async {
        final gate = Completer<Result<Place>>();
        when(() => reverse(any())).thenAnswer((_) => gate.future);
        final bloc = build();
        addTearDown(bloc.close);

        bloc.add(const BookingCurrentPositionChanged(here));
        await pumpEventQueue();
        bloc.add(BookingCurrentPositionChanged(near));
        await pumpEventQueue();
        gate.complete(const Ok(centaurus));
        await pumpEventQueue();

        verify(() => reverse(any())).called(1);
        expect(bloc.state.pickup, _current(near, address: centaurus));
      },
    );

    test('a fix 100 m or more away waits for the pending lookup, then looks '
        'up the latest fix once', () async {
      final first = Completer<Result<Place>>();
      final second = Completer<Result<Place>>();
      when(() => reverse(here)).thenAnswer((_) => first.future);
      when(() => reverse(far)).thenAnswer((_) => second.future);
      final bloc = build();
      addTearDown(bloc.close);

      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      bloc.add(BookingCurrentPositionChanged(far));
      await pumpEventQueue();
      verifyNever(() => reverse(far));

      first.complete(const Ok(centaurus));
      await pumpEventQueue();
      verify(() => reverse(far)).called(1);
      expect(bloc.state.pickup, _current(far));
      expect(bloc.state.pickupAddressStatus, _resolving);

      second.complete(const Ok(faisalMosque));
      await pumpEventQueue();

      verify(() => reverse(here)).called(1);
      expect(bloc.state.pickup, _current(far, address: faisalMosque));
      expect(bloc.state.pickupAddressStatus, _resolved);
    });

    test('a failed lookup is retried on the next fix', () async {
      final answers = [
        const Err<Place>(NetworkFailure()),
        const Ok<Place>(centaurus),
      ];
      when(() => reverse(any())).thenAnswer((_) async => answers.removeAt(0));
      final bloc = build();
      addTearDown(bloc.close);

      bloc.add(const BookingCurrentPositionChanged(here));
      await pumpEventQueue();
      expect(bloc.state.pickup, _current(here));
      expect(bloc.state.pickupAddressStatus, _failed);
      bloc.add(BookingCurrentPositionChanged(near));
      await pumpEventQueue();

      verify(() => reverse(any())).called(2);
      expect(bloc.state.pickup, _current(near, address: centaurus));
    });
  });

  blocTest<BookingBloc, BookingState>(
    'a repeated save failure is a new state so it can be shown again',
    setUp: () => when(
      () => save(any()),
    ).thenAnswer((_) async => const Err(CacheFailure())),
    build: build,
    act: (bloc) async {
      bloc.add(const BookingPlaceChosen(PlaceTarget.home, centaurus));
      await pumpEventQueue();
      bloc.add(const BookingPlaceChosen(PlaceTarget.home, centaurus));
    },
    expect: () => [
      const BookingState(failure: CacheFailure()),
      const BookingState(),
      const BookingState(failure: CacheFailure()),
    ],
  );

  group('BookingState', () {
    test('searchOrigin prefers pickup, then GPS, then the city', () {
      expect(
        const BookingState(
          currentPosition: here,
          pickup: faisalMosque,
        ).searchOrigin,
        faisalMosque.coordinates,
      );
      expect(const BookingState(currentPosition: here).searchOrigin, here);
      expect(
        const BookingState().searchOrigin,
        const Coordinates(33.6938, 73.0652),
      );
    });

    test('completesWith', () {
      const empty = BookingState();
      const withPickup = BookingState(pickup: faisalMosque);
      const withDropoff = BookingState(dropoff: centaurus);

      expect(empty.completesWith(PlaceTarget.dropoff), isFalse);
      expect(withPickup.completesWith(PlaceTarget.dropoff), isTrue);
      expect(empty.completesWith(PlaceTarget.pickup), isFalse);
      expect(withDropoff.completesWith(PlaceTarget.pickup), isTrue);
      expect(empty.completesWith(PlaceTarget.home), isTrue);
      expect(empty.completesWith(PlaceTarget.work), isTrue);
    });

    test('initialPinFor starts at the existing place or the best guess', () {
      const state = BookingState(
        currentPosition: here,
        pickup: faisalMosque,
        dropoff: centaurus,
      );

      expect(
        state.initialPinFor(PlaceTarget.pickup),
        faisalMosque.coordinates,
      );
      expect(state.initialPinFor(PlaceTarget.dropoff), centaurus.coordinates);
      expect(
        state.initialPinFor(PlaceTarget.home),
        faisalMosque.coordinates,
      );
      expect(
        const BookingState(currentPosition: here).initialPinFor(
          PlaceTarget.pickup,
        ),
        here,
      );
    });
  });
}
