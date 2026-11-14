import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/database/user_data_cleaner.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late DbChangeNotifier notifier;
  late UserDataCleaner cleaner;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    notifier = DbChangeNotifier();
    cleaner = UserDataCleaner(db, notifier);
  });

  tearDown(() async {
    await notifier.dispose();
    if (db.isOpen) await db.close();
  });

  test('deletes every user-scoped table and notifies each one', () async {
    await db.insert(DbTables.savedPlaces, {
      'id': '1',
      'kind': 'home',
      'place_id': 'p',
      'name': 'n',
      'address': 'a',
      'latitude': 1.0,
      'longitude': 2.0,
      'created_at': 0,
      'updated_at': 0,
    });
    await db.insert(DbTables.recentSearches, {
      'id': 'r',
      'name': 'n',
      'address': 'a',
      'latitude': 1.0,
      'longitude': 2.0,
      'last_used_at': 0,
    });
    await db.insert(DbTables.ridesCache, {
      'id': 'ride',
      'rider_id': 'u',
      'status': 'completed',
      'ride_type': 'economy',
      'pickup': '{}',
      'dropoff': '{}',
      'route': '{}',
      'base_fare': 0,
      'distance_charge': 0,
      'time_charge': 0,
      'subtotal': 0,
      'minimum_applied': 0,
      'fare': 0,
      'discount': 0,
      'fare_total': 0,
      'payment_method': '{}',
      'requested_at': 0,
      'cached_at': 0,
    });
    final changes = <String>[];
    final sub = notifier.changes.listen(changes.add);

    await cleaner.clearUserTables();
    await pumpEventQueue();
    await sub.cancel();

    expect(await db.query(DbTables.savedPlaces), isEmpty);
    expect(await db.query(DbTables.recentSearches), isEmpty);
    expect(await db.query(DbTables.ridesCache), isEmpty);
    expect(changes, DbTables.userScoped);
  });

  test('wraps database errors in CacheException', () async {
    await db.close();

    await expectLater(
      cleaner.clearUserTables(),
      throwsA(isA<CacheException>()),
    );
  });
}
