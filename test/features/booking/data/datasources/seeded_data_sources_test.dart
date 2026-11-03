import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/data/datasources/seed_places_loader.dart';
import 'package:rydr/features/booking/data/datasources/seeded_place_search_remote_data_source.dart';
import 'package:rydr/features/booking/data/datasources/seeded_reverse_geocoding_remote_data_source.dart';
import 'package:flutter/services.dart';

import '../../../../helpers/file_asset_bundle.dart';
import '../../booking_fixtures.dart';

class _BrokenBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw Exception('missing');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SeedPlacesLoader loader;
  late SeededPlaceSearchRemoteDataSource search;
  late SeededReverseGeocodingRemoteDataSource reverse;

  setUp(() {
    loader = SeedPlacesLoader(FileAssetBundle());
    search = SeededPlaceSearchRemoteDataSource(loader, latency: Duration.zero);
    reverse = SeededReverseGeocodingRemoteDataSource(
      loader,
      latency: Duration.zero,
    );
  });

  test('the bundled file has about twenty valid places', () async {
    final places = await loader.load();

    expect(places.length, inInclusiveRange(15, 30));
    expect(places.map((p) => p.id).toSet(), hasLength(places.length));
    expect(places.every((p) => p.id.startsWith('seed:')), isTrue);
  });

  group('search', () {
    test('matches case-insensitively on name and address', () async {
      final byName = await search.search('CENTAURUS', near: blueArea);
      final byAddress = await search.search('jinnah avenue', near: blueArea);

      expect(byName.map((p) => p.name), contains('Centaurus Mall'));
      expect(byAddress, isNotEmpty);
    });

    test('every token must match', () async {
      final results = await search.search('centaurus zzz', near: blueArea);

      expect(results, isEmpty);
    });

    test('sorts by distance from the origin', () async {
      const origin = Coordinates(33.5605, 72.8495);

      final results = await search.search('al', near: origin);

      final distances = [
        for (final p in results)
          GeoMath.distanceMeters(
            origin,
            Coordinates(p.latitude, p.longitude),
          ),
      ];
      expect(distances, [...distances]..sort());
    });

    test('respects the limit', () async {
      final results = await search.search('a', near: blueArea, limit: 3);

      expect(results, hasLength(3));
    });
  });

  group('reverse', () {
    test('names the pin after the nearest seed and keeps its point', () async {
      const near = Coordinates(33.7082, 73.0508);

      final place = await reverse.reverse(near);

      expect(place.name, centaurus.name);
      expect(place.address, centaurus.address);
      expect(place.id, 'geo:33.70820,73.05080');
      expect(place.latitude, 33.7082);
    });
  });

  test('an unreadable bundle is a CacheException and can be retried', () async {
    final broken = SeedPlacesLoader(_BrokenBundle());

    await expectLater(broken.load(), throwsA(isA<CacheException>()));
    await expectLater(broken.load(), throwsA(isA<CacheException>()));
  });
}
