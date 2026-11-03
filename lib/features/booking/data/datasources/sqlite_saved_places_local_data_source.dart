import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/data/models/saved_place_model.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

class SqliteSavedPlacesLocalDataSource implements SavedPlacesLocalDataSource {
  const SqliteSavedPlacesLocalDataSource(
    this._db,
    this._notifier,
    this._clock,
    this._uuid,
  );

  static const maxRecents = 10;

  final Database _db;
  final DbChangeNotifier _notifier;
  final Clock _clock;
  final Uuid _uuid;

  @override
  Stream<List<SavedPlaceModel>> watchSavedPlaces() => _notifier.watch(
    DbTables.savedPlaces,
    () => _run(() async {
      final rows = await _db.query(DbTables.savedPlaces, orderBy: 'kind');
      return [for (final row in rows) SavedPlaceModel.fromRow(row)];
    }),
  );

  @override
  Future<void> upsertSavedPlace(SavedPlaceKind kind, PlaceModel place) async {
    final now = _clock.now().millisecondsSinceEpoch;
    await _run(
      () => _db.transaction((txn) async {
        final updated = await txn.update(
          DbTables.savedPlaces,
          {
            'place_id': place.id,
            'name': place.name,
            'address': place.address,
            'latitude': place.latitude,
            'longitude': place.longitude,
            'updated_at': now,
          },
          where: 'kind = ?',
          whereArgs: [kind.name],
        );
        if (updated == 0) {
          await txn.insert(DbTables.savedPlaces, {
            'id': _uuid.v4(),
            'kind': kind.name,
            'place_id': place.id,
            'name': place.name,
            'address': place.address,
            'latitude': place.latitude,
            'longitude': place.longitude,
            'created_at': now,
            'updated_at': now,
          });
        }
      }),
    );
    _notifier.notify(DbTables.savedPlaces);
  }

  @override
  Stream<List<PlaceModel>> watchRecentPlaces() => _notifier.watch(
    DbTables.recentSearches,
    () => _run(() async {
      final rows = await _db.query(
        DbTables.recentSearches,
        orderBy: 'last_used_at DESC, rowid DESC',
        limit: maxRecents,
      );
      return [for (final row in rows) PlaceModel.fromRecentRow(row)];
    }),
  );

  @override
  Future<void> addRecentPlace(PlaceModel place) async {
    final now = _clock.now().millisecondsSinceEpoch;
    await _run(
      () => _db.transaction((txn) async {
        await txn.insert(
          DbTables.recentSearches,
          place.toRecentRow(now),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await txn.rawDelete(
          'DELETE FROM ${DbTables.recentSearches} WHERE id NOT IN ('
          'SELECT id FROM ${DbTables.recentSearches} '
          'ORDER BY last_used_at DESC, rowid DESC LIMIT ?)',
          [maxRecents],
        );
      }),
    );
    _notifier.notify(DbTables.recentSearches);
  }

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DatabaseException {
      throw const CacheException('Saved places query failed');
    }
  }
}
