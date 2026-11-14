import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/driver/domain/services/location_publish_throttle.dart';

void main() {
  const throttle = LocationPublishThrottle();
  const origin = Coordinates(33.7, 73.05);
  final lastAt = DateTime.utc(2026, 11, 14, 10);

  final cases =
      <({String name, Duration elapsed, double meters, bool expected})>[
        (
          name: '4.9 s and 50 m is too soon',
          elapsed: const Duration(milliseconds: 4900),
          meters: 50,
          expected: false,
        ),
        (
          name: '5 s and 19.9 m is too close',
          elapsed: const Duration(seconds: 5),
          meters: 19.9,
          expected: false,
        ),
        (
          name: '5 s and just under 20 m is too close',
          elapsed: const Duration(seconds: 5),
          meters: 19.999,
          expected: false,
        ),
        (
          name: '5 s and just over 20 m publishes',
          elapsed: const Duration(seconds: 5),
          meters: 20.001,
          expected: true,
        ),
        (
          name: '4.999 s and 50 m is too soon',
          elapsed: const Duration(milliseconds: 4999),
          meters: 50,
          expected: false,
        ),
        (
          name: '60 s and 0 m has not moved',
          elapsed: const Duration(seconds: 60),
          meters: 0,
          expected: false,
        ),
      ];

  for (final c in cases) {
    test(c.name, () {
      final next = c.meters == 0
          ? origin
          : GeoMath.offset(origin, c.meters, 90);
      expect(
        throttle.shouldPublish(
          last: origin,
          lastAt: lastAt,
          next: next,
          now: lastAt.add(c.elapsed),
        ),
        c.expected,
      );
    });
  }

  test('the distance boundary sits at 20 m', () {
    expect(
      GeoMath.distanceMeters(origin, GeoMath.offset(origin, 20.001, 90)),
      greaterThanOrEqualTo(LocationPublishThrottle.minDistanceMeters),
    );
    expect(
      GeoMath.distanceMeters(origin, GeoMath.offset(origin, 19.999, 90)),
      lessThan(LocationPublishThrottle.minDistanceMeters),
    );
  });

  test('the first fix always publishes', () {
    expect(throttle.shouldPublish(next: origin, now: lastAt), isTrue);
  });
}
