import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
}
