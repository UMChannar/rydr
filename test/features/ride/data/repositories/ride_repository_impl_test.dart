import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/repositories/ride_repository_impl.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fake_clock.dart';
import '../../ride_fixtures.dart';

class _MockRemote extends Mock implements RideRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

class _FixedUuid extends Mock implements Uuid {}

void main() {
  late _MockRemote remote;
  late RideRepositoryImpl repository;
  final model = RideModel.fromEntity(sampleRide);

  setUpAll(() => registerFallbackValue(model));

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
    final uuid = _FixedUuid();
    when(uuid.v4).thenReturn(sampleRideId);
    repository = RideRepositoryImpl(
      remote: remote,
      uuid: uuid,
      clock: FakeClock(DateTime.utc(2026, 11, 8, 14)),
      logger: logger,
    );
  });

  test('a request is saved as a requested ride with a new id', () async {
    when(() => remote.createRide(any())).thenAnswer((_) async {});

    final result = await repository.requestRide(sampleRequest);

    expect((result as Ok<Ride>).value, sampleRide);
    verify(() => remote.createRide(model)).called(1);
  });

  test('watching maps the document, and null stays null', () async {
    when(
      () => remote.watchRide(sampleRideId),
    ).thenAnswer((_) => Stream.fromIterable([null, model]));

    final results = await repository.watchRide(sampleRideId).toList();

    expect((results[0] as Ok<Ride?>).value, isNull);
    expect((results[1] as Ok<Ride?>).value, sampleRide);
  });

  final cases = <Object, Failure>{
    const NetworkException(): const NetworkFailure(),
    const ServerException(): const ServerFailure(),
    StateError('boom'): const UnexpectedFailure(),
  };
  for (final MapEntry(key: error, value: failure) in cases.entries) {
    test('${error.runtimeType} on request becomes $failure', () async {
      when(() => remote.createRide(any())).thenThrow(error);

      final result = await repository.requestRide(sampleRequest);

      expect((result as Err<Ride>).failure, failure);
    });

    test('${error.runtimeType} while watching becomes $failure', () async {
      when(
        () => remote.watchRide(any()),
      ).thenAnswer((_) => Stream.error(error));

      final result = await repository.watchRide(sampleRideId).first;

      expect((result as Err<Ride?>).failure, failure);
    });
  }
}
