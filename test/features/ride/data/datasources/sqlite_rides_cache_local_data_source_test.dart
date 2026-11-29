import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/data/datasources/sqlite_rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/fake_clock.dart';
import '../../ride_history_fixtures.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late DbChangeNotifier notifier;
  late SqliteRidesCacheLocalDataSource source;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    notifier = DbChangeNotifier();
    source = SqliteRidesCacheLocalDataSource(db, notifier, FakeClock());
  });

  tearDown(() async {
    await notifier.dispose();
    if (db.isOpen) await db.close();
  });

  test('replacing a rider touches only that rider, newest first', () async {
    await source.replaceRiderRides('rider-a', [
      historyModel(id: 'a-old', riderId: 'rider-a', requestedAtMs: 100),
      historyModel(id: 'a-new', riderId: 'rider-a', requestedAtMs: 300),
    ]);
    await source.replaceRiderRides('rider-b', [
      historyModel(id: 'b-1', riderId: 'rider-b', requestedAtMs: 200),
    ]);

    await source.replaceRiderRides('rider-a', [
      historyModel(id: 'a-mid', riderId: 'rider-a', requestedAtMs: 200),
      historyModel(id: 'a-new', riderId: 'rider-a', requestedAtMs: 300),
    ]);

    final a = await source.watchRiderRides('rider-a').first;
    final b = await source.watchRiderRides('rider-b').first;
    expect(a.map((r) => r.id), ['a-new', 'a-mid']);
    expect(b.map((r) => r.id), ['b-1']);
  });

  test('replacing a driver touches only that driver', () async {
    await source.replaceDriverRides('d1', [
      historyModel(id: 'x', driverId: 'd1', requestedAtMs: 1),
    ]);
    await source.replaceDriverRides('d2', [
      historyModel(id: 'y', driverId: 'd2', requestedAtMs: 2),
    ]);

    await source.replaceDriverRides('d1', const []);

    expect(await source.watchDriverRides('d1').first, isEmpty);
    expect((await source.watchDriverRides('d2').first).single.id, 'y');
  });

  test('a replace with an empty list clears that rider', () async {
    await source.replaceRiderRides('r', [historyModel(riderId: 'r')]);

    await source.replaceRiderRides('r', const []);

    expect(await db.query(DbTables.ridesCache), isEmpty);
  });

  test('the review and tip survive the cache', () async {
    final rated = historyModel(
      review: const DriverReviewModel(stars: 5, ratedAtMs: 7),
      tip: 5000,
    );
    await source.upsert(rated);

    expect(await source.watchRide(rated.id).first, rated);
  });

  test('watching re-emits after a replace and after an upsert', () async {
    final emissions = <List<String>>[];
    final sub = source
        .watchRiderRides('r')
        .listen((rides) => emissions.add([for (final r in rides) r.id]));
    await pumpEventQueue();

    await source.replaceRiderRides('r', [
      historyModel(id: 'one', riderId: 'r'),
    ]);
    await pumpEventQueue();
    await source.upsert(
      historyModel(id: 'two', riderId: 'r', requestedAtMs: 2000),
    );
    await pumpEventQueue();
    await sub.cancel();

    expect(emissions, [
      <String>[],
      ['one'],
      ['two', 'one'],
    ]);
  });

  test('watchRide is null until cached and follows upserts', () async {
    final emissions = <String?>[];
    final sub = source.watchRide('ride-1').listen((r) => emissions.add(r?.id));
    await pumpEventQueue();

    await source.upsert(historyModel());
    await pumpEventQueue();
    await source.upsert(historyModel(status: RideStatus.cancelledByRider));
    await pumpEventQueue();
    await sub.cancel();

    expect(emissions, [null, 'ride-1', 'ride-1']);
    expect(
      (await source.watchRide('ride-1').first)!.status,
      RideStatus.cancelledByRider,
    );
  });

  test('a corrupt row surfaces as a CacheException on the stream', () async {
    await source.upsert(historyModel(riderId: 'r'));
    await db.update(DbTables.ridesCache, {'route': '{not json'});

    await expectLater(
      source.watchRiderRides('r'),
      emitsError(isA<CacheException>()),
    );
  });

  test('database errors become CacheException', () async {
    await db.close();

    await expectLater(
      source.replaceRiderRides('r', [historyModel()]),
      throwsA(isA<CacheException>()),
    );
    await expectLater(
      source.upsert(historyModel()),
      throwsA(isA<CacheException>()),
    );
    await expectLater(
      source.watchRide('ride-1'),
      emitsError(isA<CacheException>()),
    );
  });
}
