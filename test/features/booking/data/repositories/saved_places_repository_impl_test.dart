import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/data/models/saved_place_model.dart';
import 'package:rydr/features/booking/data/repositories/saved_places_repository_impl.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

import '../../booking_fixtures.dart';

class _MockLocal extends Mock implements SavedPlacesLocalDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockLocal local;
  late SavedPlacesRepositoryImpl repository;
  final model = PlaceModel.fromEntity(centaurus);

  setUpAll(() => registerFallbackValue(SavedPlaceKind.home));
  setUpAll(() => registerFallbackValue(model));

  setUp(() {
    local = _MockLocal();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = SavedPlacesRepositoryImpl(local: local, logger: logger);
  });

  test('watchSavedPlaces maps models to entities', () async {
    when(() => local.watchSavedPlaces()).thenAnswer(
      (_) => Stream.value([
        SavedPlaceModel(
          id: 'row',
          kind: SavedPlaceKind.home,
          placeId: centaurus.id,
          name: centaurus.name,
          address: centaurus.address,
          latitude: centaurus.coordinates.latitude,
          longitude: centaurus.coordinates.longitude,
        ),
      ]),
    );

    final result = await repository.watchSavedPlaces().first;

    expect((result as Ok<List<SavedPlace>>).value.single.place, centaurus);
  });

  test('watchRecentPlaces maps models and turns errors into Err', () async {
    when(() => local.watchRecentPlaces()).thenAnswer(
      (_) => Stream.fromFutures([
        Future.value([model]),
        Future<List<PlaceModel>>.error(const CacheException()),
      ]),
    );

    final results = await repository.watchRecentPlaces().toList();

    expect((results[0] as Ok<List<Place>>).value, [centaurus]);
    expect((results[1] as Err<List<Place>>).failure, const CacheFailure());
  });

  test('savePlace passes the kind and model through', () async {
    when(() => local.upsertSavedPlace(any(), any())).thenAnswer((_) async {});

    final result = await repository.savePlace(SavedPlaceKind.work, centaurus);

    expect(result, isA<Ok<void>>());
    verify(() => local.upsertSavedPlace(SavedPlaceKind.work, model)).called(1);
  });

  test('savePlace maps a CacheException', () async {
    when(
      () => local.upsertSavedPlace(any(), any()),
    ).thenThrow(const CacheException());

    final result = await repository.savePlace(SavedPlaceKind.work, centaurus);

    expect((result as Err<void>).failure, const CacheFailure());
  });

  test('addRecentPlace passes the model through and maps errors', () async {
    when(() => local.addRecentPlace(any())).thenAnswer((_) async {});
    expect(await repository.addRecentPlace(centaurus), isA<Ok<void>>());

    when(() => local.addRecentPlace(any())).thenThrow(const CacheException());
    final failed = await repository.addRecentPlace(centaurus);

    expect((failed as Err<void>).failure, const CacheFailure());
  });
}
