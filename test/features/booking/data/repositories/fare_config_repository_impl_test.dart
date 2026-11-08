import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/fare_config_model.dart';
import 'package:rydr/features/booking/data/repositories/fare_config_repository_impl.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

class _MockLocal extends Mock implements FareConfigLocalDataSource {}

class _MockRemote extends Mock implements FareConfigRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockLocal local;
  late _MockRemote remote;
  late FareConfigRepositoryImpl repository;

  final defaultsModel = FareConfigModel.fromEntity(FareConfig.defaults);
  final cachedModel = FareConfigModel({
    for (final type in RideType.values)
      type: const RideTypeRate(
        baseFare: 1,
        perKm: 2,
        perMinute: 3,
        minimumFare: 4,
      ),
  });
  final freshModel = FareConfigModel({
    for (final type in RideType.values)
      type: const RideTypeRate(
        baseFare: 5,
        perKm: 6,
        perMinute: 7,
        minimumFare: 8,
      ),
  });

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  setUpAll(() => registerFallbackValue(defaultsModel));

  setUp(() {
    local = _MockLocal();
    remote = _MockRemote();
    final logger = _MockLogger();
    when(
      () => logger.warning(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    when(() => local.save(any())).thenAnswer((_) async {});
    repository = FareConfigRepositoryImpl(
      local: local,
      remote: remote,
      logger: logger,
    );
  });

  test(
    'a local hit returns the local rates and refreshes in the background',
    () async {
      when(() => local.read()).thenAnswer((_) async => cachedModel);
      when(() => remote.fetch()).thenAnswer((_) async => freshModel);

      final result = await repository.getFareConfig();

      expect((result as Ok<FareConfig>).value, cachedModel.toEntity());
      await settle();
      verify(() => remote.fetch()).called(1);
      verify(() => local.save(freshModel)).called(1);
      final next = await repository.getFareConfig();
      expect((next as Ok<FareConfig>).value, freshModel.toEntity());
    },
  );

  test('a failing background refresh keeps the local rates', () async {
    when(() => local.read()).thenAnswer((_) async => cachedModel);
    when(() => remote.fetch()).thenThrow(const NetworkException());

    final result = await repository.getFareConfig();
    await settle();

    expect((result as Ok<FareConfig>).value, cachedModel.toEntity());
    verifyNever(() => local.save(any()));
    final next = await repository.getFareConfig();
    expect((next as Ok<FareConfig>).value, cachedModel.toEntity());
  });

  test('a local miss fetches, saves and returns the remote rates', () async {
    when(() => local.read()).thenAnswer((_) async => null);
    when(() => remote.fetch()).thenAnswer((_) async => freshModel);

    final result = await repository.getFareConfig();

    expect((result as Ok<FareConfig>).value, freshModel.toEntity());
    verify(() => local.save(freshModel)).called(1);
  });

  test('a local CacheException is a miss', () async {
    when(() => local.read()).thenThrow(const CacheException());
    when(() => remote.fetch()).thenAnswer((_) async => freshModel);

    final result = await repository.getFareConfig();

    expect((result as Ok<FareConfig>).value, freshModel.toEntity());
  });

  test('when nothing answers the default rates are served', () async {
    when(() => local.read()).thenAnswer((_) async => null);
    when(() => remote.fetch()).thenThrow(const ServerException());

    final result = await repository.getFareConfig();

    expect((result as Ok<FareConfig>).value, FareConfig.defaults);
    verifyNever(() => local.save(any()));
  });

  test('a failing cache write still returns the remote rates', () async {
    when(() => local.read()).thenAnswer((_) async => null);
    when(() => remote.fetch()).thenAnswer((_) async => freshModel);
    when(() => local.save(any())).thenThrow(const CacheException());

    final result = await repository.getFareConfig();

    expect((result as Ok<FareConfig>).value, freshModel.toEntity());
  });

  test('the second call is served from memory', () async {
    when(() => local.read()).thenAnswer((_) async => null);
    when(() => remote.fetch()).thenAnswer((_) async => freshModel);
    await repository.getFareConfig();

    final result = await repository.getFareConfig();

    expect((result as Ok<FareConfig>).value, freshModel.toEntity());
    verify(() => local.read()).called(1);
    verify(() => remote.fetch()).called(1);
  });
}
