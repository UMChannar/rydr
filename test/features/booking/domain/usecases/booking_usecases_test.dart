import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/repositories/places_repository.dart';
import 'package:rydr/features/booking/domain/repositories/saved_places_repository.dart';
import 'package:rydr/features/booking/domain/usecases/add_recent_place.dart';
import 'package:rydr/features/booking/domain/usecases/reverse_geocode.dart';
import 'package:rydr/features/booking/domain/usecases/save_place.dart';
import 'package:rydr/features/booking/domain/usecases/save_place_params.dart';
import 'package:rydr/features/booking/domain/usecases/search_places.dart';
import 'package:rydr/features/booking/domain/usecases/search_places_params.dart';
import 'package:rydr/features/booking/domain/usecases/watch_recent_places.dart';
import 'package:rydr/features/booking/domain/usecases/watch_saved_places.dart';

import '../../booking_fixtures.dart';

class _MockPlaces extends Mock implements PlacesRepository {}

class _MockSaved extends Mock implements SavedPlacesRepository {}

void main() {
  late _MockPlaces places;
  late _MockSaved saved;

  setUpAll(() => registerFallbackValue(blueArea));

  setUp(() {
    places = _MockPlaces();
    saved = _MockSaved();
  });

  group('SearchPlaces', () {
    test('a short query returns no places without calling the repo', () async {
      final result = await SearchPlaces(places)(
        const SearchPlacesParams(query: ' a ', near: blueArea),
      );

      expect((result as Ok<List<Place>>).value, isEmpty);
      verifyZeroInteractions(places);
    });

    test('passes the normalized query and origin through', () async {
      when(
        () => places.search('f-7 markaz', near: blueArea),
      ).thenAnswer((_) async => const Ok([centaurus]));

      final result = await SearchPlaces(places)(
        const SearchPlacesParams(query: '  f-7   markaz ', near: blueArea),
      );

      expect((result as Ok<List<Place>>).value, [centaurus]);
    });

    test('forwards a failure', () async {
      when(
        () => places.search(any(), near: any(named: 'near')),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      final result = await SearchPlaces(places)(
        const SearchPlacesParams(query: 'abc', near: blueArea),
      );

      expect((result as Err<List<Place>>).failure, const NetworkFailure());
    });
  });

  test('ReverseGeocode delegates to the repository', () async {
    when(
      () => places.reverseGeocode(blueArea),
    ).thenAnswer((_) async => const Ok(centaurus));

    final result = await ReverseGeocode(places)(blueArea);

    expect((result as Ok<Place>).value, centaurus);
  });

  test('WatchSavedPlaces and WatchRecentPlaces delegate', () async {
    const savedPlace = SavedPlace(
      id: '1',
      kind: SavedPlaceKind.home,
      place: centaurus,
    );
    when(
      () => saved.watchSavedPlaces(),
    ).thenAnswer((_) => Stream.value(const Ok([savedPlace])));
    when(
      () => saved.watchRecentPlaces(),
    ).thenAnswer((_) => Stream.value(const Ok([centaurus])));

    final savedResult = await WatchSavedPlaces(saved)(const NoParams()).first;
    final recentResult = await WatchRecentPlaces(saved)(const NoParams()).first;

    expect((savedResult as Ok<List<SavedPlace>>).value, [savedPlace]);
    expect((recentResult as Ok<List<Place>>).value, [centaurus]);
  });

  test('SavePlace and AddRecentPlace delegate', () async {
    when(
      () => saved.savePlace(SavedPlaceKind.work, centaurus),
    ).thenAnswer((_) async => const Ok(null));
    when(
      () => saved.addRecentPlace(centaurus),
    ).thenAnswer((_) async => const Ok(null));

    final saveResult = await SavePlace(saved)(
      const SavePlaceParams(kind: SavedPlaceKind.work, place: centaurus),
    );
    final recentResult = await AddRecentPlace(saved)(centaurus);

    expect(saveResult, isA<Ok<void>>());
    expect(recentResult, isA<Ok<void>>());
    verify(() => saved.savePlace(SavedPlaceKind.work, centaurus)).called(1);
    verify(() => saved.addRecentPlace(centaurus)).called(1);
  });
}
