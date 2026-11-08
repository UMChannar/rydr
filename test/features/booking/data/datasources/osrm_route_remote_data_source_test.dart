import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/datasources/osrm_route_remote_data_source.dart';

import '../../../../helpers/fake_clock.dart';

void main() {
  const from = Coordinates(33.7, 73.05);
  const to = Coordinates(33.75, 73.1);
  const okBody =
      '{"code": "Ok", "routes": [{"distance": 6400.4, "duration": 1080.2, '
      '"geometry": "_izlhA~rlgdF_{geC~ywl@"}]}';

  late FakeClock clock;
  late List<Duration> waits;
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request) handler;

  OsrmRouteRemoteDataSource build() => OsrmRouteRemoteDataSource(
    JsonHttpClient(
      MockClient((request) {
        requests.add(request);
        return handler(request);
      }),
      userAgent: 'rydr-test',
    ),
    baseUrl: 'https://osrm.test',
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
    handler = (_) async => http.Response(okBody, 200);
  });

  test('requests lng,lat pairs with a full polyline6 overview', () async {
    final route = await build().route(from, to);

    final uri = requests.single.url;
    expect(
      uri.path,
      '/route/v1/driving/73.050000,33.700000;73.100000,33.750000',
    );
    expect(uri.queryParameters, {
      'overview': 'full',
      'geometries': 'polyline6',
    });
    expect(route!.distanceMeters, 6400);
    expect(route.durationSeconds, 1080);
    expect(route.points, hasLength(2));
  });

  test('a code other than Ok is no route', () async {
    handler = (_) async => http.Response('{"code": "NoRoute"}', 200);

    expect(await build().route(from, to), isNull);
  });

  test('an empty routes list is no route', () async {
    handler = (_) async => http.Response('{"code": "Ok", "routes": []}', 200);

    expect(await build().route(from, to), isNull);
  });

  test('an unexpected body is a ServerException', () async {
    handler = (_) async => http.Response('[1, 2]', 200);

    await expectLater(
      build().route(from, to),
      throwsA(isA<ServerException>()),
    );
  });

  test('an HTTP error is a ServerException', () async {
    handler = (_) async => http.Response('', 500);

    await expectLater(
      build().route(from, to),
      throwsA(isA<ServerException>()),
    );
  });

  test('a second request within a second waits for the remainder', () async {
    final source = build();

    await source.route(from, to);
    clock.advance(const Duration(milliseconds: 300));
    await source.route(from, to);

    expect(waits, [const Duration(milliseconds: 700)]);
    expect(requests, hasLength(2));
  });

  test('requests never overlap', () async {
    final gates = <Completer<http.Response>>[];
    var running = 0;
    var maxRunning = 0;
    handler = (_) {
      running++;
      maxRunning = running > maxRunning ? running : maxRunning;
      final gate = Completer<http.Response>();
      gates.add(gate);
      return gate.future.whenComplete(() => running--);
    };
    final source = build();

    final first = source.route(from, to);
    final second = source.route(from, to);
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(1));

    gates[0].complete(http.Response(okBody, 200));
    await first;
    await Future<void>.delayed(Duration.zero);
    expect(gates, hasLength(2));
    gates[1].complete(http.Response(okBody, 200));
    await second;

    expect(maxRunning, 1);
  });

  test('a failed request does not block the next one', () async {
    handler = (_) async => http.Response('', 500);
    final source = build();
    await expectLater(source.route(from, to), throwsA(isA<ServerException>()));

    handler = (_) async => http.Response(okBody, 200);

    expect(await source.route(from, to), isNotNull);
  });
}
