import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/features/booking/data/datasources/photon_place_search_remote_data_source.dart';

import '../../booking_fixtures.dart';

void main() {
  late http.Request seen;

  PhotonPlaceSearchRemoteDataSource sourceFor(String body, {int status = 200}) {
    final client = MockClient((request) async {
      seen = request;
      return http.Response(body, status);
    });
    return PhotonPlaceSearchRemoteDataSource(
      JsonHttpClient(client, userAgent: 'rydr-test'),
      baseUrl: 'https://photon.test',
    );
  }

  test('sends the bias, bbox, limit and language', () async {
    final source = sourceFor('{"features": []}');

    await source.search('centaurus mall', near: blueArea);

    expect(seen.url.origin, 'https://photon.test');
    expect(seen.url.path, '/api/');
    expect(seen.url.queryParameters, {
      'q': 'centaurus mall',
      'lat': '33.6938',
      'lon': '73.0652',
      'limit': '8',
      'lang': 'en',
      'bbox': '60.87,23.69,77.84,37.08',
    });
    expect(seen.headers['User-Agent'], 'rydr-test');
  });

  test('maps GeoJSON features and skips nameless ones', () async {
    final source = sourceFor('''
{"features": [
  {"geometry": {"coordinates": [73.0507, 33.7081]},
   "properties": {"osm_type": "W", "osm_id": 7, "name": "Centaurus Mall",
                  "street": "Jinnah Avenue", "city": "Islamabad"}},
  {"geometry": {"coordinates": [73.0, 33.0]},
   "properties": {"osm_type": "N", "osm_id": 8, "city": "Islamabad"}}
]}''');

    final places = await source.search('cen', near: blueArea, limit: 3);

    expect(places, hasLength(1));
    expect(places.single.id, 'osm:W7');
    expect(places.single.name, 'Centaurus Mall');
    expect(places.single.address, 'Jinnah Avenue, Islamabad');
    expect(seen.url.queryParameters['limit'], '3');
  });

  test('a response without features is a ServerException', () async {
    final source = sourceFor('{"oops": true}');

    await expectLater(
      source.search('cen', near: blueArea),
      throwsA(isA<ServerException>()),
    );
  });

  test('an HTTP error is a ServerException', () async {
    final source = sourceFor('nope', status: 503);

    await expectLater(
      source.search('cen', near: blueArea),
      throwsA(isA<ServerException>()),
    );
  });
}
