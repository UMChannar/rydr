import 'dart:math' as math;

import 'package:path/path.dart';
import 'package:rydr/core/database/migrations.dart';
import 'package:sqflite/sqflite.dart';

abstract final class AppDatabase {
  static const fileName = 'rydr.db';

  /// Opens the database. [onDowngrade] deletes and recreates the file: every
  /// table is a cache or local demo data, and this prevents "table already
  /// exists" errors after switching between branches whose migration
  /// versions differ.
  static Future<Database> open({
    String? path,
    Map<int, List<String>> migrations = kMigrations,
  }) async {
    if (migrations.isEmpty) {
      throw ArgumentError('migrations must not be empty');
    }
    final dbPath = path ?? join(await getDatabasesPath(), fileName);
    final version = migrations.keys.reduce(math.max);
    return openDatabase(
      dbPath,
      version: version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) =>
          runMigrations(db, from: 0, to: version, migrations: migrations),
      onDowngrade: onDatabaseDowngradeDelete,
      onUpgrade: (db, oldVersion, newVersion) => runMigrations(
        db,
        from: oldVersion,
        to: newVersion,
        migrations: migrations,
      ),
    );
  }
}

Future<void> runMigrations(
  DatabaseExecutor db, {
  required int from,
  required int to,
  required Map<int, List<String>> migrations,
}) async {
  final batch = db.batch();
  for (var v = from + 1; v <= to; v++) {
    final statements = migrations[v];
    if (statements == null) throw StateError('Missing migration v$v');
    for (final sql in statements) {
      batch.execute(sql);
    }
  }
  await batch.commit(noResult: true);
}
