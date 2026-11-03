import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/datasources/nominatim_reverse_geocoding_remote_data_source.dart';

import '../../../../helpers/fake_clock.dart';

void main() {
  late FakeClock clock;
  late List<Duration> waits;
  late List<http.Request> requests;
  late String body;

  NominatimReverseGeocodingRemoteDataSource build() =>
      NominatimReverseGeocodingRemoteDataSource(
        JsonHttpClient(
          MockClient((request) async {
            requests.add(request);
            return http.Response(body, 200);
          }),
          userAgent: 'rydr-test',
        ),
        baseUrl: 'https://nominatim.test',
        clock: clock,
        wait: (duration) async {
          waits.add(duration);
          clock.advance(duration);
        },
      );

  setUp(() {
    clock = FakeClock();
    waits = [];
    requests = [];
    body =
        '{"name": "Kohsar Market", "address": {"road": "Street 7", '
        '"city": "Islamabad"}}';
  });

  test('sends the reverse request and keeps the requested point', () async {
    final source = build();
    const at = Coordinates(33.7, 73.05);

    final place = await source.reverse(at);

    expect(requests.single.url.path, '/reverse');
    expect(requests.single.url.queryParameters, {
      'lat': '33.700000',
      'lon': '73.050000',
      'format': 'jsonv2',
      'zoom': '18',
      'addressdetails': '1',
      'accept-language': 'en',
    });
    expect(place.name, 'Kohsar Market');
    expect(place.latitude, 33.7);
    expect(place.longitude, 73.05);
  });

  test('an error body is a ServerException', () async {
    body = '{"error": "Unable to geocode"}';
    final source = build();

    await expectLater(
      source.reverse(const Coordinates(0, 0)),
      throwsA(isA<ServerException>()),
    );
  });

  test('a second request within a second waits for the remainder', () async {
    final source = build();

    await source.reverse(const Coordinates(33.7, 73.05));
    clock.advance(const Duration(milliseconds: 400));
    await source.reverse(const Coordinates(33.8, 73.15));

    expect(waits, [const Duration(milliseconds: 600)]);
    expect(requests, hasLength(2));
  });

  test('no wait when a second has already passed', () async {
    final source = build();

    await source.reverse(const Coordinates(33.7, 73.05));
    clock.advance(const Duration(seconds: 2));
    await source.reverse(const Coordinates(33.8, 73.15));

    expect(waits, isEmpty);
  });

  test('concurrent calls run one after another', () async {
    final source = build();

    await Future.wait([
      source.reverse(const Coordinates(33.7, 73.05)),
      source.reverse(const Coordinates(33.8, 73.15)),
      source.reverse(const Coordinates(33.9, 73.25)),
    ]);

    expect(requests, hasLength(3));
    expect(waits, [const Duration(seconds: 1), const Duration(seconds: 1)]);
  });

  test(
    'a repeat of the same point (4 decimals) is served from cache',
    () async {
      final source = build();

      final first = await source.reverse(const Coordinates(33.70001, 73.05001));
      final second = await source.reverse(
        const Coordinates(33.70002, 73.05002),
      );

      expect(requests, hasLength(1));
      expect(second.name, first.name);
      expect(second.latitude, 33.70002);
    },
  );

  test('a failed request does not block the next one', () async {
    body = 'not json';
    final source = build();
    await expectLater(
      source.reverse(const Coordinates(33.7, 73.05)),
      throwsA(isA<ServerException>()),
    );

    body = '{"name": "Ok"}';
    final place = await source.reverse(const Coordinates(33.8, 73.15));

    expect(place.name, 'Ok');
  });

  test('the cache keeps at most 50 entries', () async {
    final source = build();
    clock.advance(const Duration(days: 1));
    for (var i = 0; i < 51; i++) {
      clock.advance(const Duration(seconds: 2));
      await source.reverse(Coordinates(33 + i / 100, 73));
    }
    expect(requests, hasLength(51));

    // The newest entry is cached; the oldest was evicted.
    await source.reverse(const Coordinates(33.5, 73));
    expect(requests, hasLength(51));
    clock.advance(const Duration(seconds: 2));
    await source.reverse(const Coordinates(33, 73));
    expect(requests, hasLength(52));
  });

  test('a cache hit keeps the entry alive, so the least recently used is '
      'evicted', () async {
    final source = build();
    clock.advance(const Duration(days: 1));
    for (var i = 0; i < 50; i++) {
      clock.advance(const Duration(seconds: 2));
      await source.reverse(Coordinates(33 + i / 100, 73));
    }
    // Touch the oldest entry, then add one more to force an eviction.
    await source.reverse(const Coordinates(33, 73));
    clock.advance(const Duration(seconds: 2));
    await source.reverse(const Coordinates(34, 73));
    expect(requests, hasLength(51));

    await source.reverse(const Coordinates(33, 73));
    expect(requests, hasLength(51));
    clock.advance(const Duration(seconds: 2));
    await source.reverse(const Coordinates(33.01, 73));
    expect(requests, hasLength(52));
  });

  test('queued requests never overlap in flight', () async {
    var inFlight = 0;
    var maxInFlight = 0;
    final gates = <Completer<http.Response>>[];
    final source = NominatimReverseGeocodingRemoteDataSource(
      JsonHttpClient(
        MockClient((request) {
          inFlight++;
          if (inFlight > maxInFlight) maxInFlight = inFlight;
          final gate = Completer<http.Response>();
          gates.add(gate);
          return gate.future.whenComplete(() => inFlight--);
        }),
        userAgent: 'rydr-test',
      ),
      baseUrl: 'https://nominatim.test',
      clock: clock,
      wait: (duration) async => clock.advance(duration),
    );

    final calls = Future.wait([
      source.reverse(const Coordinates(33.7, 73.05)),
      source.reverse(const Coordinates(33.8, 73.15)),
      source.reverse(const Coordinates(33.9, 73.25)),
    ]);
    for (var i = 0; i < 3; i++) {
      await pumpEventQueue();
      expect(gates, hasLength(i + 1));
      gates[i].complete(http.Response(body, 200));
    }
    await calls;

    expect(maxInFlight, 1);
  });

  test('the gap before the next request holds after a failed one', () async {
    var failNext = true;
    final source = NominatimReverseGeocodingRemoteDataSource(
      JsonHttpClient(
        MockClient((request) async {
          if (failNext) {
            failNext = false;
            throw http.ClientException('down');
          }
          return http.Response(body, 200);
        }),
        userAgent: 'rydr-test',
      ),
      baseUrl: 'https://nominatim.test',
      clock: clock,
      wait: (duration) async {
        waits.add(duration);
        clock.advance(duration);
      },
    );

    await expectLater(
      source.reverse(const Coordinates(33.7, 73.05)),
      throwsA(isA<NetworkException>()),
    );
    clock.advance(const Duration(milliseconds: 300));
    await source.reverse(const Coordinates(33.8, 73.15));

    expect(waits, [const Duration(milliseconds: 700)]);
  });
}
