import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';

void main() {
  const islamabad = Coordinates(33.6844, 73.0479);
  const lahore = Coordinates(31.5204, 74.3587);

  test('distance Islamabad to Lahore is about 270 km', () {
    final meters = GeoMath.distanceMeters(islamabad, lahore);
    expect(meters, closeTo(270000, 270000 * 0.05));
    expect(
      GeoMath.distanceMeters(islamabad, lahore),
      closeTo(GeoMath.distanceMeters(lahore, islamabad), 1e-6),
    );
    expect(GeoMath.distanceMeters(islamabad, islamabad), 0);
  });

  test('offset then distance and bearing round trip', () {
    for (final bearing in [0.0, 45.0, 135.0, 225.0, 315.0]) {
      final moved = GeoMath.offset(islamabad, 1000, bearing);
      expect(GeoMath.distanceMeters(islamabad, moved), closeTo(1000, 0.5));
      expect(GeoMath.bearingDegrees(islamabad, moved), closeTo(bearing, 0.5));
    }
  });

  test('bearings for the four compass directions', () {
    const origin = Coordinates(10, 20);
    expect(
      GeoMath.bearingDegrees(origin, const Coordinates(11, 20)),
      closeTo(0, 1e-6),
    );
    expect(
      GeoMath.bearingDegrees(origin, const Coordinates(10, 21)),
      closeTo(90, 0.5),
    );
    expect(
      GeoMath.bearingDegrees(origin, const Coordinates(9, 20)),
      closeTo(180, 1e-6),
    );
    expect(
      GeoMath.bearingDegrees(origin, const Coordinates(10, 19)),
      closeTo(270, 0.5),
    );
  });

  test('bearing is always within 0..360', () {
    final b = GeoMath.bearingDegrees(
      const Coordinates(10, 20),
      const Coordinates(10, 19),
    );
    expect(b, inInclusiveRange(0, 360));
  });
}
