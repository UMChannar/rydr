import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/data/datasources/sqlite_fare_config_local_data_source.dart';
import 'package:rydr/features/booking/data/models/fare_config_model.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../helpers/fake_clock.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late FakeClock clock;
  late SqliteFareConfigLocalDataSource source;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    clock = FakeClock();
    source = SqliteFareConfigLocalDataSource(db, clock);
  });

  tearDown(() => db.close());

  test('reads nothing before anything is saved', () async {
    expect(await source.read(), isNull);
  });

  test('saves and reads every ride type', () async {
    final model = FareConfigModel.fromEntity(FareConfig.defaults);

    await source.save(model);

    expect(await source.read(), model);
    final rows = await db.query(DbTables.fareConfig);
    expect(rows, hasLength(3));
    expect(rows.first['updated_at'], clock.now().millisecondsSinceEpoch);
  });

  test('a partial config reads as null', () async {
    await source.save(
      const FareConfigModel({
        RideType.bike: RideTypeRate(
          baseFare: 1,
          perKm: 1,
          perMinute: 1,
          minimumFare: 1,
        ),
      }),
    );

    expect(await source.read(), isNull);
  });

  test('saving again replaces the rates', () async {
    await source.save(FareConfigModel.fromEntity(FareConfig.defaults));
    const changed = RideTypeRate(
      baseFare: 7,
      perKm: 8,
      perMinute: 9,
      minimumFare: 10,
    );

    await source.save(const FareConfigModel({RideType.bike: changed}));

    final model = (await source.read())!;
    expect(model.rates[RideType.bike], changed);
    expect(await db.query(DbTables.fareConfig), hasLength(3));
  });

  test('a database error is a CacheException', () async {
    await db.close();

    await expectLater(source.read(), throwsA(isA<CacheException>()));
    await expectLater(
      source.save(FareConfigModel.fromEntity(FareConfig.defaults)),
      throwsA(isA<CacheException>()),
    );
  });
}
