import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/data/datasources/simulated_route_remote_data_source.dart';

void main() {
  const source = SimulatedRouteRemoteDataSource(latency: Duration.zero);
  const from = Coordinates(33.69, 73.05);
  const to = Coordinates(33.73, 73.09);

  test('starts at the pickup and ends exactly at the drop-off', () async {
    final route = (await source.route(from, to))!;

    expect(route.points.first, from);
    expect(route.points.last, to);
  });

  test('goes along the pickup latitude, then the drop-off longitude', () async {
    final route = (await source.route(from, to))!;

    const corner = Coordinates(33.69, 73.09);
    expect(route.points, contains(corner));
    final cornerIndex = route.points.indexOf(corner);
    expect(
      route.points.take(cornerIndex + 1).map((p) => p.latitude),
      everyElement(33.69),
    );
    expect(
      route.points.skip(cornerIndex).map((p) => p.longitude),
      everyElement(73.09),
    );
  });

  test('points are about 50 m apart at most', () async {
    final route = (await source.route(from, to))!;

    for (var i = 1; i < route.points.length; i++) {
      expect(
        GeoMath.distanceMeters(route.points[i - 1], route.points[i]),
        lessThanOrEqualTo(50.5),
      );
    }
  });

  test('distance is the length of the path and time is at 30 km/h', () async {
    final route = (await source.route(from, to))!;

    expect(route.distanceMeters, greaterThan(0));
    var meters = 0.0;
    for (var i = 1; i < route.points.length; i++) {
      meters += GeoMath.distanceMeters(route.points[i - 1], route.points[i]);
    }
    expect(route.distanceMeters, meters.round());
    expect(route.durationSeconds, (meters / (30000 / 3600)).round());
  });

  test('waits for the latency', () async {
    const slow = SimulatedRouteRemoteDataSource(
      latency: Duration(milliseconds: 30),
    );
    final watch = Stopwatch()..start();

    await slow.route(from, to);

    expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(25));
  });
}
