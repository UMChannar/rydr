import 'dart:math' as math;

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';

/// Measuring and walking along a path of points.
abstract final class PolylineMath {
  static const double _metersPerDegree = 111194.9266;

  /// The length of the path, 0 for fewer than two points.
  static double lengthMeters(List<Coordinates> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += GeoMath.distanceMeters(points[i - 1], points[i]);
    }
    return total;
  }

  /// The point [meters] along the path and the direction of travel there.
  /// [meters] is clamped to the path; a single point has bearing 0. Throws an
  /// [ArgumentError] for an empty path, which has no point to return.
  static ({Coordinates point, double bearing}) pointAt(
    List<Coordinates> points,
    double meters,
  ) {
    if (points.isEmpty) throw ArgumentError('An empty path has no points');
    if (points.length == 1) return (point: points.first, bearing: 0);
    var remaining = math.max(0, meters);
    var lastBearing = 0.0;
    for (var i = 1; i < points.length; i++) {
      final from = points[i - 1];
      final to = points[i];
      final length = GeoMath.distanceMeters(from, to);
      if (length > 0) lastBearing = GeoMath.bearingDegrees(from, to);
      if (remaining <= length && length > 0) {
        final t = remaining / length;
        return (
          point: Coordinates(
            from.latitude + (to.latitude - from.latitude) * t,
            from.longitude + (to.longitude - from.longitude) * t,
          ),
          bearing: lastBearing,
        );
      }
      remaining -= length;
    }
    return (point: points.last, bearing: lastBearing);
  }

  /// How far along the path the point nearest [position] is, in metres.
  /// Uses a flat local approximation, which is accurate over city distances.
  static double distanceAlong(List<Coordinates> points, Coordinates position) {
    if (points.length < 2) return 0;
    final cosLat = math.cos(position.latitude * math.pi / 180);
    double x(Coordinates c) =>
        (c.longitude - position.longitude) * _metersPerDegree * cosLat;
    double y(Coordinates c) =>
        (c.latitude - position.latitude) * _metersPerDegree;

    var travelled = 0.0;
    var bestDistance = double.infinity;
    var bestAlong = 0.0;
    for (var i = 1; i < points.length; i++) {
      final ax = x(points[i - 1]);
      final ay = y(points[i - 1]);
      final dx = x(points[i]) - ax;
      final dy = y(points[i]) - ay;
      final squared = dx * dx + dy * dy;
      final t = squared == 0
          ? 0.0
          : ((-ax * dx - ay * dy) / squared).clamp(0.0, 1.0);
      final px = ax + dx * t;
      final py = ay + dy * t;
      final distance = px * px + py * py;
      final segment = GeoMath.distanceMeters(points[i - 1], points[i]);
      if (distance < bestDistance) {
        bestDistance = distance;
        bestAlong = travelled + segment * t;
      }
      travelled += segment;
    }
    return bestAlong;
  }
}
