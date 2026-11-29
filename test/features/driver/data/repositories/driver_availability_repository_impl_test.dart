import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/data/repositories/driver_availability_repository_impl.dart';

import '../../../../helpers/fake_clock.dart';
import '../../driver_fixtures.dart';

class _MockRemote extends Mock implements DriverRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockRemote remote;
  late DriverAvailabilityRepositoryImpl repository;
  final now = DateTime.utc(2026, 11, 14, 9);

  setUpAll(
    () => registerFallbackValue(
      DriverLocationModel.fromEntity(
        sampleDriverLocation,
        updatedAtMs: 0,
        isOnline: true,
      ),
    ),
  );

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
    repository = DriverAvailabilityRepositoryImpl(
      remote: remote,
      clock: FakeClock(now),
      logger: logger,
    );
  });

  test('goOnline writes an online model stamped by the clock', () async {
    when(() => remote.setOnline(any())).thenAnswer((_) async {});
    final result = await repository.goOnline(sampleDriverLocation);
    expect(result, isA<Ok<void>>());
    final model =
        verify(() => remote.setOnline(captureAny())).captured.single
            as DriverLocationModel;
    expect(model.isOnline, isTrue);
    expect(model.updatedAtMs, now.millisecondsSinceEpoch);
  });

  test('publishLocation stamps the update with the clock', () async {
    when(() => remote.updateLocation(any())).thenAnswer((_) async {});
    await repository.publishLocation(sampleDriverLocation);
    final model =
        verify(() => remote.updateLocation(captureAny())).captured.single
            as DriverLocationModel;
    expect(model.updatedAtMs, now.millisecondsSinceEpoch);
  });

  test('goOffline forwards the driver id', () async {
    when(() => remote.setOffline(any())).thenAnswer((_) async {});
    expect(await repository.goOffline(sampleDriverId), isA<Ok<void>>());
    verify(() => remote.setOffline(sampleDriverId)).called(1);
  });

  test('a ServerException becomes a ServerFailure', () async {
    when(() => remote.setOnline(any())).thenThrow(const ServerException());
    when(() => remote.updateLocation(any())).thenThrow(const ServerException());
    when(() => remote.setOffline(any())).thenThrow(const ServerException());

    for (final result in [
      await repository.goOnline(sampleDriverLocation),
      await repository.publishLocation(sampleDriverLocation),
      await repository.goOffline(sampleDriverId),
    ]) {
      expect(result, isA<Err<void>>());
      expect((result as Err<void>).failure, isA<ServerFailure>());
    }
  });

  group('watchLocation', () {
    test('maps each model to an entity and null to null', () async {
      final model = DriverLocationModel.fromEntity(
        sampleDriverLocation,
        updatedAtMs: 1,
        isOnline: true,
      );
      when(
        () => remote.watchDriver(sampleDriverId),
      ).thenAnswer((_) => Stream.fromIterable([null, model]));
      final results = await repository.watchLocation(sampleDriverId).toList();
      expect((results[0] as Ok<DriverLocation?>).value, isNull);
      expect((results[1] as Ok<DriverLocation?>).value, sampleDriverLocation);
    });

    test('a stream error becomes a Failure result', () async {
      when(
        () => remote.watchDriver(sampleDriverId),
      ).thenAnswer((_) => Stream.error(const ServerException()));
      final results = await repository.watchLocation(sampleDriverId).toList();
      expect(
        (results.single as Err<DriverLocation?>).failure,
        isA<ServerFailure>(),
      );
    });
  });

  group('watchOnlineSessions', () {
    final since = DateTime.utc(2026, 11, 8);

    test('maps each list of models to entities', () async {
      when(
        () => remote.watchOnlineSessions(sampleDriverId, since: since),
      ).thenAnswer(
        (_) => Stream.value(const [
          OnlineSessionModel(startedAtMs: 1000, endedAtMs: 2000),
          OnlineSessionModel(startedAtMs: 3000),
        ]),
      );
      final results = await repository
          .watchOnlineSessions(sampleDriverId, since: since)
          .toList();
      expect((results.single as Ok<List<OnlineSession>>).value, [
        OnlineSession(
          start: DateTime.fromMillisecondsSinceEpoch(1000, isUtc: true),
          end: DateTime.fromMillisecondsSinceEpoch(2000, isUtc: true),
        ),
        OnlineSession(
          start: DateTime.fromMillisecondsSinceEpoch(3000, isUtc: true),
        ),
      ]);
    });

    test('a stream error becomes a Failure result', () async {
      when(
        () => remote.watchOnlineSessions(sampleDriverId, since: since),
      ).thenAnswer((_) => Stream.error(const ServerException()));
      final results = await repository
          .watchOnlineSessions(sampleDriverId, since: since)
          .toList();
      expect(
        (results.single as Err<List<OnlineSession>>).failure,
        isA<ServerFailure>(),
      );
    });
  });
}
