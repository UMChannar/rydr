import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/reverse_geocoding_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/data/repositories/places_repository_impl.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

import '../../booking_fixtures.dart';

class _MockSearch extends Mock implements PlaceSearchRemoteDataSource {}

class _MockReverse extends Mock implements ReverseGeocodingRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockSearch searchSource;
  late _MockReverse reverseSource;
  late PlacesRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(blueArea));

  setUp(() {
    searchSource = _MockSearch();
    reverseSource = _MockReverse();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = PlacesRepositoryImpl(
      search: searchSource,
      reverse: reverseSource,
      logger: logger,
    );
  });

  group('search', () {
    test('maps models to entities', () async {
      when(
        () => searchSource.search('cen', near: blueArea),
      ).thenAnswer((_) async => [PlaceModel.fromEntity(centaurus)]);

      final result = await repository.search('cen', near: blueArea);

      expect((result as Ok<List<Place>>).value, [centaurus]);
    });

    final cases = <Object, Failure>{
      const NetworkException(): const NetworkFailure(),
      const ServerException(): const ServerFailure(),
      StateError('boom'): const UnexpectedFailure(),
    };
    cases.forEach((error, failure) {
      test('${error.runtimeType} becomes ${failure.runtimeType}', () async {
        when(
          () => searchSource.search(
            any(),
            near: any(named: 'near'),
            limit: any(named: 'limit'),
          ),
        ).thenThrow(error);

        final result = await repository.search('cen', near: blueArea);

        expect((result as Err<List<Place>>).failure, failure);
      });
    });
  });

  group('reverseGeocode', () {
    test('maps the model to an entity', () async {
      when(
        () => reverseSource.reverse(blueArea),
      ).thenAnswer((_) async => PlaceModel.fromEntity(centaurus));

      final result = await repository.reverseGeocode(blueArea);

      expect((result as Ok<Place>).value, centaurus);
    });

    test('an exception becomes a failure', () async {
      when(
        () => reverseSource.reverse(any()),
      ).thenThrow(const NetworkException());

      final result = await repository.reverseGeocode(
        const Coordinates(33.7, 73.0),
      );

      expect((result as Err<Place>).failure, const NetworkFailure());
    });
  });
}
