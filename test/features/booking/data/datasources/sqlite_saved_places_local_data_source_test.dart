import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/constants/db_tables.dart';
import 'package:rydr/core/database/app_database.dart';
import 'package:rydr/core/database/db_change_notifier.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/data/datasources/sqlite_saved_places_local_data_source.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../../../helpers/fake_clock.dart';

PlaceModel _place(String id, {String? name}) => PlaceModel(
  id: id,
  name: name ?? 'Place $id',
  address: 'Address $id',
  latitude: 33.7,
  longitude: 73.05,
);

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Database db;
  late DbChangeNotifier notifier;
  late FakeClock clock;
  late SqliteSavedPlacesLocalDataSource source;

  setUp(() async {
    db = await AppDatabase.open(path: inMemoryDatabasePath);
    notifier = DbChangeNotifier();
    clock = FakeClock();
    source = SqliteSavedPlacesLocalDataSource(
      db,
      notifier,
      clock,
      const Uuid(),
    );
  });

  tearDown(() async {
    await notifier.dispose();
    if (db.isOpen) await db.close();
  });

  group('saved places', () {
    test('starts empty', () async {
      expect(await source.watchSavedPlaces().first, isEmpty);
    });

    test('saves home and work as separate rows', () async {
      await source.upsertSavedPlace(SavedPlaceKind.home, _place('a'));
      await source.upsertSavedPlace(SavedPlaceKind.work, _place('b'));

      final saved = await source.watchSavedPlaces().first;

      expect(saved.map((s) => s.kind), [
        SavedPlaceKind.home,
        SavedPlaceKind.work,
      ]);
    });

    test(
      'saving home again updates the same row and keeps created_at',
      () async {
        await source.upsertSavedPlace(SavedPlaceKind.home, _place('a'));
        final before = (await db.query(DbTables.savedPlaces)).single;
        clock.advance(const Duration(hours: 1));

        await source.upsertSavedPlace(
          SavedPlaceKind.home,
          _place('b', name: 'New home'),
        );

        final rows = await db.query(DbTables.savedPlaces);
        expect(rows, hasLength(1));
        expect(rows.single['id'], before['id']);
        expect(rows.single['created_at'], before['created_at']);
        expect(rows.single['updated_at'], isNot(before['updated_at']));
        expect(rows.single['name'], 'New home');
        expect(rows.single['place_id'], 'b');
      },
    );

    test('the stream re-emits after a write', () async {
      final emissions = <int>[];
      final sub = source.watchSavedPlaces().listen(
        (list) => emissions.add(list.length),
      );
      await pumpEventQueue();

      await source.upsertSavedPlace(SavedPlaceKind.home, _place('a'));
      await pumpEventQueue();
      await sub.cancel();

      expect(emissions, [0, 1]);
    });
  });

  group('recent places', () {
    test('newest first and deduplicated by id', () async {
      await source.addRecentPlace(_place('a'));
      clock.advance(const Duration(minutes: 1));
      await source.addRecentPlace(_place('b'));
      clock.advance(const Duration(minutes: 1));
      await source.addRecentPlace(_place('a', name: 'A again'));

      final recents = await source.watchRecentPlaces().first;

      expect(recents.map((p) => p.id), ['a', 'b']);
      expect(recents.first.name, 'A again');
    });

    test('same-millisecond writes keep insertion order', () async {
      await source.addRecentPlace(_place('a'));
      await source.addRecentPlace(_place('b'));

      final recents = await source.watchRecentPlaces().first;

      expect(recents.map((p) => p.id), ['b', 'a']);
    });

    test('keeps only the 10 newest', () async {
      for (var i = 0; i < 12; i++) {
        clock.advance(const Duration(minutes: 1));
        await source.addRecentPlace(_place('p$i'));
      }

      final recents = await source.watchRecentPlaces().first;

      expect(recents, hasLength(10));
      expect(recents.first.id, 'p11');
      expect(recents.last.id, 'p2');
      expect(await db.query(DbTables.recentSearches), hasLength(10));
    });

    test('the stream re-emits after a write', () async {
      final emissions = <List<String>>[];
      final sub = source.watchRecentPlaces().listen(
        (list) => emissions.add([for (final p in list) p.id]),
      );
      await pumpEventQueue();

      await source.addRecentPlace(_place('a'));
      await pumpEventQueue();
      await sub.cancel();

      expect(emissions, [
        <String>[],
        ['a'],
      ]);
    });
  });

  test('database errors become CacheException', () async {
    await db.close();

    await expectLater(
      source.addRecentPlace(_place('a')),
      throwsA(isA<CacheException>()),
    );
    await expectLater(
      source.upsertSavedPlace(SavedPlaceKind.home, _place('a')),
      throwsA(isA<CacheException>()),
    );
  });
}
