import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/booking/data/datasources/fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/models/fare_config_model.dart';
import 'package:sqflite/sqflite.dart';

class SqliteFareConfigLocalDataSource implements FareConfigLocalDataSource {
  const SqliteFareConfigLocalDataSource(this._db, this._clock);

  final Database _db;
  final Clock _clock;

  @override
  Future<FareConfigModel?> read() => _run(() async {
    final rows = await _db.query(DbTables.fareConfig);
    final config = FareConfigModel.fromRows(rows);
    return config.isComplete ? config : null;
  });

  @override
  Future<void> save(FareConfigModel config) => _run(
    () => _db.transaction((txn) async {
      for (final row in config.toRows(_clock.now())) {
        await txn.insert(
          DbTables.fareConfig,
          row,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }),
  );

  Future<T> _run<T>(Future<T> Function() body) async {
    try {
      return await body();
    } on DatabaseException {
      throw const CacheException('Fare config storage failed');
    }
  }
}
