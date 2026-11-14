import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/core/utils/polyline_math.dart';

void main() {
  const a = Coordinates(33.7, 73.05);
  final b = GeoMath.offset(a, 1000, 90);
  final c = GeoMath.offset(b, 500, 0);
  final path = [a, b, c];

  test('lengthMeters sums the segments', () {
    expect(PolylineMath.lengthMeters(path), closeTo(1500, 1));
  });

  test('lengthMeters is 0 for empty, single and repeated points', () {
    expect(PolylineMath.lengthMeters(const []), 0);
    expect(PolylineMath.lengthMeters(const [a]), 0);
    expect(PolylineMath.lengthMeters(const [a, a]), 0);
  });

  group('pointAt', () {
    test('0 is the start, heading along the first segment', () {
      final result = PolylineMath.pointAt(path, 0);
      expect(result.point, a);
      expect(result.bearing, closeTo(90, 0.5));
    });

    test('interpolates inside a segment', () {
      final result = PolylineMath.pointAt(path, 500);
      expect(GeoMath.distanceMeters(a, result.point), closeTo(500, 1));
      expect(result.bearing, closeTo(90, 0.5));
    });

    test('crosses a corner and takes the next segment bearing', () {
      final result = PolylineMath.pointAt(path, 1250);
      expect(GeoMath.distanceMeters(b, result.point), closeTo(250, 1));
      expect(result.bearing, closeTo(0, 0.5));
    });

    test('is clamped at both ends', () {
      expect(PolylineMath.pointAt(path, -50).point, a);
      final end = PolylineMath.pointAt(path, 99999);
      expect(end.point, c);
      expect(end.bearing, closeTo(0, 0.5));
    });

    test('a single point is returned with bearing 0', () {
      final result = PolylineMath.pointAt(const [a], 100);
      expect(result.point, a);
      expect(result.bearing, 0);
    });

    test('skips repeated points', () {
      final result = PolylineMath.pointAt([a, a, b], 100);
      expect(GeoMath.distanceMeters(a, result.point), closeTo(100, 1));
    });

    test('an empty path is rejected', () {
      expect(() => PolylineMath.pointAt(const [], 1), throwsArgumentError);
    });
  });

  group('distanceAlong', () {
    test('a point on the path measures its distance from the start', () {
      final onPath = GeoMath.offset(a, 400, 90);
      expect(PolylineMath.distanceAlong(path, onPath), closeTo(400, 2));
    });

    test('a point past the corner counts the first segment', () {
      final onPath = GeoMath.offset(b, 200, 0);
      expect(PolylineMath.distanceAlong(path, onPath), closeTo(1200, 2));
    });

    test('a point off the path projects onto the nearest segment', () {
      final beside = GeoMath.offset(GeoMath.offset(a, 600, 90), 80, 180);
      expect(PolylineMath.distanceAlong(path, beside), closeTo(600, 3));
    });

    test('points before the start and after the end are clamped', () {
      expect(
        PolylineMath.distanceAlong(path, GeoMath.offset(a, 300, 270)),
        closeTo(0, 1),
      );
      expect(
        PolylineMath.distanceAlong(path, GeoMath.offset(c, 300, 0)),
        closeTo(1500, 1),
      );
    });

    test('empty, single and zero-length paths give 0', () {
      expect(PolylineMath.distanceAlong(const [], a), 0);
      expect(PolylineMath.distanceAlong(const [a], a), 0);
      expect(PolylineMath.distanceAlong(const [a, a], b), 0);
    });
  });
}
