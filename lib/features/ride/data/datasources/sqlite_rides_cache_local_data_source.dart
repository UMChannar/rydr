import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/data/datasources/rides_cache_local_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_cache_row.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:sqflite/sqflite.dart';

class SqliteRidesCacheLocalDataSource implements RidesCacheLocalDataSource {
  const SqliteRidesCacheLocalDataSource(this._db, this._notifier, this._clock);

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;

  @override
  Stream<List<RideModel>> watchRiderRides(String riderId) =>
      _watchList('rider_id', riderId);

  @override
  Stream<List<RideModel>> watchDriverRides(String driverId) =>
      _watchList('driver_id', driverId);

  Stream<List<RideModel>> _watchList(String column, String uid) =>
      _notifier.watch(
        DbTables.ridesCache,
        () => _run(() async {
          final rows = await _db.query(
            DbTables.ridesCache,
            where: '$column = ?',
            whereArgs: [uid],
            orderBy: 'requested_at DESC, id',
          );
          return [for (final row in rows) RideCacheRow.toModel(row)];
        }),
      );

  @override
  Stream<RideModel?> watchRide(String id) => _notifier.watch(
    DbTables.ridesCache,
    () => _run(() async {
      final rows = await _db.query(
        DbTables.ridesCache,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      return rows.isEmpty ? null : RideCacheRow.toModel(rows.single);
    }),
  );

  @override
  Future<void> replaceRiderRides(String riderId, List<RideModel> rides) =>
      _replace('rider_id', riderId, rides);

  @override
  Future<void> replaceDriverRides(String driverId, List<RideModel> rides) =>
      _replace('driver_id', driverId, rides);

  Future<void> _replace(
    String column,
    String uid,
    List<RideModel> rides,
  ) async {
    final cachedAt = _clock.now().millisecondsSinceEpoch;
    await _run(
      () => _db.transaction((txn) async {
        await txn.delete(
          DbTables.ridesCache,
          where: '$column = ?',
          whereArgs: [uid],
        );
        for (final ride in rides) {
          await txn.insert(
            DbTables.ridesCache,
            RideCacheRow.fromModel(ride, cachedAtMs: cachedAt),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }),
    );
    _notifier.notify(DbTables.ridesCache);
  }

  @override
  Future<void> upsert(RideModel ride) async {
    final cachedAt = _clock.now().millisecondsSinceEpoch;
    await _run(
      () => _db.insert(
        DbTables.ridesCache,
        RideCacheRow.fromModel(ride, cachedAtMs: cachedAt),
        conflictAlgorithm: ConflictAlgorithm.replace,
      ),
    );
    _notifier.notify(DbTables.ridesCache);
  }

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DatabaseException {
      throw const CacheException('Ride cache query failed');
    }
  }
}
