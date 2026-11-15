import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/datasources/rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/repositories/ride_history_repository_impl.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../../ride_history_fixtures.dart';

class _MockRemote extends Mock implements RideRemoteDataSource {}

class _MockLocal extends Mock implements RidesCacheLocalDataSource {}

class _MockLogger extends Mock implements AppLogger {}

List<String> _ids(Result<List<Ride>> result) => [
  for (final ride in (result as Ok<List<Ride>>).value) ride.id,
];

void main() {
  late _MockRemote remote;
  late _MockLocal local;
  late RideHistoryRepositoryImpl repository;
  late StreamController<List<RideModel>> cache;

  final cached = historyModel(id: 'cached');
  final fresh = historyModel(id: 'fresh', requestedAtMs: 2000);

  setUpAll(() => registerFallbackValue(cached));

  setUp(() {
    remote = _MockRemote();
    local = _MockLocal();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = RideHistoryRepositoryImpl(
      remote: remote,
      local: local,
      logger: logger,
    );
    cache = StreamController<List<RideModel>>();
    when(() => local.watchRiderRides(any())).thenAnswer((_) => cache.stream);
    when(() => local.watchDriverRides(any())).thenAnswer((_) => cache.stream);
    when(() => local.replaceRiderRides(any(), any())).thenAnswer((i) async {
      cache.add(i.positionalArguments[1] as List<RideModel>);
    });
    when(() => local.replaceDriverRides(any(), any())).thenAnswer((i) async {
      cache.add(i.positionalArguments[1] as List<RideModel>);
    });
  });

  // Not awaited: closing a controller nobody listened to never completes.
  tearDown(() => unawaited(cache.close()));

  group('watchRiderTrips', () {
    test('cached first, then the refreshed rides', () async {
      final remoteAnswer = Completer<List<RideModel>>();
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) => remoteAnswer.future);
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add([cached]);
      await pumpEventQueue();

      // The remote has not answered, and the cache is already shown.
      expect(results.map(_ids), [
        ['cached'],
      ]);

      remoteAnswer.complete([fresh]);
      await pumpEventQueue();

      expect(results.map(_ids), [
        ['cached'],
        ['fresh'],
      ]);
      verify(() => local.replaceRiderRides('r', [fresh])).called(1);
      await sub.cancel();
    });

    test('an empty cache shows nothing until the remote answers', () async {
      final remoteAnswer = Completer<List<RideModel>>();
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) => remoteAnswer.future);
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add(const []);
      await pumpEventQueue();
      expect(results, isEmpty);

      remoteAnswer.complete([fresh]);
      await pumpEventQueue();

      expect(results.map(_ids), [
        ['fresh'],
      ]);
      await sub.cancel();
    });

    test('an empty cache and an empty remote emit an empty list', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) async => const []);
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add(const []);
      await pumpEventQueue();

      expect(results.map(_ids), [isEmpty]);
      await sub.cancel();
    });

    test('an empty cache and a failing remote emit an Err', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenThrow(const NetworkException('offline'));
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add(const []);
      await pumpEventQueue();

      expect(results, hasLength(1));
      expect((results.single as Err).failure, isA<NetworkFailure>());
      await sub.cancel();
    });

    test('cached rides stay when the remote fails, with no Err', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenThrow(const ServerException('boom'));
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add([cached]);
      await pumpEventQueue();

      expect(results.map(_ids), [
        ['cached'],
      ]);
      await sub.cancel();
    });

    test('a local error becomes a CacheFailure', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) async => const []);
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.addError(const CacheException('bad row'));
      await pumpEventQueue();

      expect((results.first as Err).failure, isA<CacheFailure>());
      await sub.cancel();
    });

    test('cancelling stops listening to the cache', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) async => const []);
      final sub = repository.watchRiderTrips('r').listen((_) {});
      await pumpEventQueue();

      await sub.cancel();

      expect(cache.hasListener, isFalse);
    });

    test('cancelling mid-refresh never writes the cache', () async {
      final remoteAnswer = Completer<List<RideModel>>();
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) => remoteAnswer.future);
      final sub = repository.watchRiderTrips('r').listen((_) {});
      cache.add(const []);
      await pumpEventQueue();

      await sub.cancel();
      remoteAnswer.complete([fresh]);
      await pumpEventQueue();

      verifyNever(() => local.replaceRiderRides(any(), any()));
    });

    test('a failed cache write is not later read as no rides', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) async => [fresh]);
      when(
        () => local.replaceRiderRides(any(), any()),
      ).thenThrow(const CacheException('disk full'));
      final results = <Result<List<Ride>>>[];
      final sub = repository.watchRiderTrips('r').listen(results.add);

      cache.add(const []);
      await pumpEventQueue();
      expect(results, hasLength(1));
      expect((results.single as Err).failure, isA<CacheFailure>());

      cache.add(const []);
      await pumpEventQueue();

      expect(results, everyElement(isA<Err<List<Ride>>>()));
      await sub.cancel();
    });

    test('closing the cache stream closes the output', () async {
      when(
        () => remote.fetchRiderHistory(any()),
      ).thenAnswer((_) async => const []);
      final done = expectLater(
        repository.watchRiderTrips('r'),
        emitsThrough(emitsDone),
      );
      cache.add(const []);
      await pumpEventQueue();

      await cache.close();

      await done;
    });
  });

  test('watchDriverTrips reads and refreshes the driver side', () async {
    when(
      () => remote.fetchDriverHistory(any()),
    ).thenAnswer((_) async => [fresh]);
    final results = <Result<List<Ride>>>[];
    final sub = repository.watchDriverTrips('d').listen(results.add);

    cache.add([cached]);
    await pumpEventQueue();

    expect(results.map(_ids), [
      ['cached'],
      ['fresh'],
    ]);
    verify(() => remote.fetchDriverHistory('d')).called(1);
    verify(() => local.replaceDriverRides('d', [fresh])).called(1);
    await sub.cancel();
  });

  test('watchDriverTrips cancelling mid-refresh never writes', () async {
    final remoteAnswer = Completer<List<RideModel>>();
    when(
      () => remote.fetchDriverHistory(any()),
    ).thenAnswer((_) => remoteAnswer.future);
    final sub = repository.watchDriverTrips('d').listen((_) {});
    cache.add(const []);
    await pumpEventQueue();

    await sub.cancel();
    remoteAnswer.complete([fresh]);
    await pumpEventQueue();

    verifyNever(() => local.replaceDriverRides(any(), any()));
  });

  group('watchTrip', () {
    late StreamController<RideModel?> tripCache;

    setUp(() {
      tripCache = StreamController<RideModel?>();
      when(() => local.watchRide(any())).thenAnswer((_) => tripCache.stream);
      when(() => local.upsert(any())).thenAnswer((i) async {
        tripCache.add(i.positionalArguments.single as RideModel);
      });
    });

    tearDown(() => unawaited(tripCache.close()));

    test('cancelling mid-refresh never upserts', () async {
      final remoteAnswer = Completer<RideModel?>();
      when(
        () => remote.getRide('ride-1'),
      ).thenAnswer((_) => remoteAnswer.future);
      final sub = repository.watchTrip('ride-1').listen((_) {});
      tripCache.add(null);
      await pumpEventQueue();

      await sub.cancel();
      remoteAnswer.complete(historyModel(id: 'ride-1'));
      await pumpEventQueue();

      verifyNever(() => local.upsert(any()));
    });

    test('upserts a history ride and emits it', () async {
      final ride = historyModel(id: 'ride-1');
      when(() => remote.getRide('ride-1')).thenAnswer((_) async => ride);
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(null);
      await pumpEventQueue();

      verify(() => local.upsert(ride)).called(1);
      expect(results.map((r) => (r as Ok<Ride?>).value?.id), ['ride-1']);
      await sub.cancel();
    });

    test('shows a cached ride at once, then the refreshed one', () async {
      final updated = historyModel(id: 'ride-1', tip: 5000);
      when(() => remote.getRide('ride-1')).thenAnswer((_) async => updated);
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(historyModel(id: 'ride-1'));
      await pumpEventQueue();

      expect(results.map((r) => (r as Ok<Ride?>).value!.tip), [0, 5000]);
      await sub.cancel();
    });

    test('does not cache a ride that is not history, but emits it', () async {
      final active = historyModel(id: 'ride-1', status: RideStatus.inProgress);
      when(() => remote.getRide('ride-1')).thenAnswer((_) async => active);
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(null);
      await pumpEventQueue();

      verifyNever(() => local.upsert(any()));
      expect(
        (results.single as Ok<Ride?>).value!.status,
        RideStatus.inProgress,
      );
      await sub.cancel();
    });

    test('a missing ride with nothing cached emits null', () async {
      when(() => remote.getRide('ride-1')).thenAnswer((_) async => null);
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(null);
      await pumpEventQueue();

      expect(results.map((r) => (r as Ok<Ride?>).value), [null]);
      await sub.cancel();
    });

    test('a failing remote with nothing cached emits an Err', () async {
      when(
        () => remote.getRide('ride-1'),
      ).thenThrow(const ServerException('boom'));
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(null);
      await pumpEventQueue();

      expect((results.single as Err).failure, isA<ServerFailure>());
      await sub.cancel();
    });

    test('a failing remote keeps the cached ride', () async {
      when(
        () => remote.getRide('ride-1'),
      ).thenThrow(const ServerException('boom'));
      final results = <Result<Ride?>>[];
      final sub = repository.watchTrip('ride-1').listen(results.add);

      tripCache.add(historyModel(id: 'ride-1'));
      await pumpEventQueue();

      expect(results.map((r) => (r as Ok<Ride?>).value?.id), ['ride-1']);
      await sub.cancel();
    });
  });
}
