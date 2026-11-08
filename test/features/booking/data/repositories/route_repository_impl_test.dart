import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/trip_route_model.dart';
import 'package:rydr/features/booking/data/repositories/route_repository_impl.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';

import '../../booking_fixtures.dart';

class _MockRemote extends Mock implements RouteRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late RouteRepositoryImpl repository;
  const to = Coordinates(33.75, 73.1);

  setUpAll(() => registerFallbackValue(blueArea));

  setUp(() {
    remote = _MockRemote();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = RouteRepositoryImpl(remote: remote, logger: logger);
  });

  test('maps the model to an entity', () async {
    when(() => remote.route(blueArea, to)).thenAnswer(
      (_) async => const TripRouteModel(
        distanceMeters: 100,
        durationSeconds: 20,
        points: [blueArea, to],
      ),
    );

    final result = await repository.getRoute(blueArea, to);

    expect(
      (result as Ok<TripRoute?>).value,
      const TripRoute(
        distanceMeters: 100,
        durationSeconds: 20,
        points: [blueArea, to],
      ),
    );
  });

  test('no route passes through as null', () async {
    when(() => remote.route(any(), any())).thenAnswer((_) async => null);

    final result = await repository.getRoute(blueArea, to);

    expect((result as Ok<TripRoute?>).value, isNull);
  });

  final cases = <Object, Failure>{
    const NetworkException(): const NetworkFailure(),
    const ServerException(): const ServerFailure(),
    StateError('boom'): const UnexpectedFailure(),
  };
  cases.forEach((error, failure) {
    test('${error.runtimeType} becomes ${failure.runtimeType}', () async {
      when(() => remote.route(any(), any())).thenThrow(error);

      final result = await repository.getRoute(blueArea, to);

      expect((result as Err<TripRoute?>).failure, failure);
    });
  });
}
