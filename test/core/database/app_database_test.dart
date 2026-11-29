import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/database/migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  final opened = <Database>[];
  Directory? tempDir;

  Future<Database> open({
    String? path,
    Map<int, List<String>>? migrations,
  }) async {
    final db = await AppDatabase.open(
      path: path ?? inMemoryDatabasePath,
      migrations: migrations ?? kMigrations,
    );
    opened.add(db);
    return db;
  }

  Future<bool> tableExists(Database db, String name) async {
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      [name],
    );
    return rows.isNotEmpty;
  }

  tearDown(() async {
    for (final db in opened) {
      if (db.isOpen) await db.close();
    }
    opened.clear();
    await tempDir?.delete(recursive: true);
    tempDir = null;
  });

  test('kMigrations keys are contiguous from 1', () {
    final keys = kMigrations.keys.toList()..sort();
    expect(keys, List.generate(keys.length, (i) => i + 1));
  });

  test('enables foreign keys', () async {
    final db = await open();

    final rows = await db.rawQuery('PRAGMA foreign_keys');

    expect(rows.single['foreign_keys'], 1);
  });

  test('onCreate runs every migration', () async {
    final db = await open(
      migrations: {
        1: ['CREATE TABLE a (id TEXT PRIMARY KEY)'],
        2: ['CREATE TABLE b (id TEXT PRIMARY KEY)'],
      },
    );

    expect(await tableExists(db, 'a'), isTrue);
    expect(await tableExists(db, 'b'), isTrue);
    expect(await db.getVersion(), 2);
  });

  test('onUpgrade runs only the new migrations and keeps data', () async {
    tempDir = await Directory.systemTemp.createTemp('rydr_db_test');
    final path = '${tempDir!.path}/test.db';
    const v1 = ['CREATE TABLE a (id TEXT PRIMARY KEY)'];
    final first = await open(path: path, migrations: {1: v1});
    await first.insert('a', {'id': 'x'});
    await first.close();

    final second = await open(
      path: path,
      migrations: {
        1: v1,
        2: ['CREATE TABLE b (id TEXT PRIMARY KEY)'],
      },
    );

    expect(await tableExists(second, 'b'), isTrue);
    expect(await second.query('a'), hasLength(1));
  });

  test('a gap in migrations throws StateError', () async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    opened.add(db);

    await expectLater(
      runMigrations(db, from: 0, to: 2, migrations: {1: <String>[]}),
      throwsStateError,
    );
  });

  test('empty migrations throw ArgumentError', () {
    expect(
      () => AppDatabase.open(path: inMemoryDatabasePath, migrations: {}),
      throwsArgumentError,
    );
  });

  test('downgrade deletes and recreates the database', () async {
    tempDir = await Directory.systemTemp.createTemp('rydr_db_test');
    final path = '${tempDir!.path}/test.db';
    const a = 'CREATE TABLE a (id TEXT PRIMARY KEY)';
    const b = 'CREATE TABLE b (id TEXT PRIMARY KEY)';
    final first = await open(
      path: path,
      migrations: {
        1: [a],
        2: [b],
      },
    );
    await first.close();

    final second = await open(
      path: path,
      migrations: {
        1: [a],
      },
    );

    expect(await second.getVersion(), 1);
    expect(await tableExists(second, 'b'), isFalse);
    expect(await tableExists(second, 'a'), isTrue);
  });

  test('v2 creates the saved places and recent searches tables', () async {
    final db = await open();

    expect(await tableExists(db, DbTables.savedPlaces), isTrue);
    expect(await tableExists(db, DbTables.recentSearches), isTrue);
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    expect(
      indexes.map((r) => r['name']),
      containsAll([
        'idx_saved_places_kind_unique',
        'idx_recent_searches_last_used_at',
      ]),
    );
  });

  test('v3 creates the fare config table keyed by ride type', () async {
    final db = await open();

    expect(await tableExists(db, DbTables.fareConfig), isTrue);
    Map<String, Object?> row(int perKm) => {
      'ride_type': 'bike',
      'base_fare': 1,
      'per_km': perKm,
      'per_minute': 1,
      'minimum_fare': 1,
      'updated_at': 0,
    };
    await db.insert(DbTables.fareConfig, row(1));
    await expectLater(
      db.insert(DbTables.fareConfig, row(2)),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('upgrading from v2 adds the fare config table and keeps data', () async {
    tempDir = await Directory.systemTemp.createTemp('rydr_db_test');
    final path = '${tempDir!.path}/test.db';
    final first = await open(
      path: path,
      migrations: {for (final e in kMigrations.entries.take(2)) e.key: e.value},
    );
    await first.insert(DbTables.recentSearches, {
      'id': 'r',
      'name': 'n',
      'address': 'a',
      'latitude': 1.0,
      'longitude': 2.0,
      'last_used_at': 0,
    });
    await first.close();

    final second = await open(path: path);

    expect(await second.getVersion(), kMigrations.length);
    expect(await tableExists(second, DbTables.fareConfig), isTrue);
    expect(await second.query(DbTables.recentSearches), hasLength(1));
  });

  test('v4 creates the rides cache table and both indexes', () async {
    final db = await open();

    expect(await db.getVersion(), 4);
    expect(await tableExists(db, DbTables.ridesCache), isTrue);
    final indexes = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'index'",
    );
    expect(
      indexes.map((r) => r['name']),
      containsAll(['idx_rides_cache_rider', 'idx_rides_cache_driver']),
    );
  });

  test(
    'upgrading from v3 adds the rides cache and keeps fare config',
    () async {
      tempDir = await Directory.systemTemp.createTemp('rydr_db_test');
      final path = '${tempDir!.path}/test.db';
      final first = await open(
        path: path,
        migrations: {
          for (final e in kMigrations.entries.take(3)) e.key: e.value,
        },
      );
      await first.insert(DbTables.fareConfig, {
        'ride_type': 'bike',
        'base_fare': 1,
        'per_km': 1,
        'per_minute': 1,
        'minimum_fare': 1,
        'updated_at': 0,
      });
      await first.close();

      final second = await open(path: path);

      expect(await second.getVersion(), 4);
      expect(await tableExists(second, DbTables.ridesCache), isTrue);
      expect(await second.query(DbTables.fareConfig), hasLength(1));
    },
  );

  test('saved places allow one home and one work only', () async {
    final db = await open();
    Map<String, Object?> row(String id, String kind) => {
      'id': id,
      'kind': kind,
      'place_id': 'p',
      'name': 'n',
      'address': 'a',
      'latitude': 1.0,
      'longitude': 2.0,
      'created_at': 0,
      'updated_at': 0,
    };
    await db.insert(DbTables.savedPlaces, row('1', 'home'));
    await db.insert(DbTables.savedPlaces, row('2', 'work'));

    await expectLater(
      db.insert(DbTables.savedPlaces, row('3', 'home')),
      throwsA(isA<DatabaseException>()),
    );
  });
}
