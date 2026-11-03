import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/usecases/watch_recent_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_saved_places.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';

import '../../booking_fixtures.dart';

class _MockWatchSaved extends Mock implements WatchSavedPlaces {}

class _MockWatchRecents extends Mock implements WatchRecentPlaces {}

void main() {
  late _MockWatchSaved watchSaved;
  late _MockWatchRecents watchRecents;
  late StreamController<Result<List<SavedPlace>>> saved;
  late StreamController<Result<List<Place>>> recents;

  const home = SavedPlace(
    id: 'h',
    kind: SavedPlaceKind.home,
    place: centaurus,
  );
  const work = SavedPlace(
    id: 'w',
    kind: SavedPlaceKind.work,
    place: faisalMosque,
  );

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    watchSaved = _MockWatchSaved();
    watchRecents = _MockWatchRecents();
    saved = StreamController();
    recents = StreamController();
    when(() => watchSaved(any())).thenAnswer((_) => saved.stream);
    when(() => watchRecents(any())).thenAnswer((_) => recents.stream);
  });

  tearDown(() async {
    await saved.close();
    await recents.close();
  });

  PlaceShortcutsBloc build() => PlaceShortcutsBloc(watchSaved, watchRecents);

  blocTest<PlaceShortcutsBloc, PlaceShortcutsState>(
    'is loading until both streams have answered',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceShortcutsSubscriptionRequested());
      await pumpEventQueue();
      saved.add(const Ok([home, work]));
      await pumpEventQueue();
      recents.add(const Ok([centaurus]));
    },
    expect: () => [
      const PlaceShortcutsState(status: PlaceShortcutsStatus.loading),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.loading,
        home: home,
        work: work,
      ),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.success,
        home: home,
        work: work,
        recents: [centaurus],
      ),
    ],
  );

  blocTest<PlaceShortcutsBloc, PlaceShortcutsState>(
    'empty data is a success with unset slots',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceShortcutsSubscriptionRequested());
      await pumpEventQueue();
      saved.add(const Ok([]));
      recents.add(const Ok([]));
    },
    expect: () => [
      const PlaceShortcutsState(status: PlaceShortcutsStatus.loading),
      const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    ],
  );

  blocTest<PlaceShortcutsBloc, PlaceShortcutsState>(
    'updates follow later writes and an emptied slot is cleared',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceShortcutsSubscriptionRequested());
      await pumpEventQueue();
      saved.add(const Ok([home]));
      recents.add(const Ok([]));
      await pumpEventQueue();
      saved.add(const Ok([work]));
    },
    verify: (bloc) {
      expect(bloc.state.home, isNull);
      expect(bloc.state.work, work);
      expect(bloc.state.status, PlaceShortcutsStatus.success);
    },
  );

  blocTest<PlaceShortcutsBloc, PlaceShortcutsState>(
    'a stream error is a failure and the next data recovers',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceShortcutsSubscriptionRequested());
      await pumpEventQueue();
      recents.add(const Ok([]));
      saved.add(const Err(CacheFailure()));
      await pumpEventQueue();
      saved.add(const Ok([home]));
    },
    expect: () => [
      const PlaceShortcutsState(status: PlaceShortcutsStatus.loading),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.failure,
        failure: CacheFailure(),
      ),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.success,
        home: home,
      ),
    ],
  );

  blocTest<PlaceShortcutsBloc, PlaceShortcutsState>(
    'data from one stream does not hide the other stream failing',
    build: build,
    act: (bloc) async {
      bloc.add(const PlaceShortcutsSubscriptionRequested());
      await pumpEventQueue();
      saved.add(const Err(CacheFailure()));
      await pumpEventQueue();
      recents.add(const Ok([centaurus]));
    },
    expect: () => [
      const PlaceShortcutsState(status: PlaceShortcutsStatus.loading),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.failure,
        failure: CacheFailure(),
      ),
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.failure,
        recents: [centaurus],
        failure: CacheFailure(),
      ),
    ],
  );
}
