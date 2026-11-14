import 'dart:math' as math;

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/polyline_math.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';

abstract final class TripEta {
  /// Progress of [position] along [route]. The time left is the route's
  /// duration scaled by the share of its length still to go, so it counts down
  /// however fast the car moves. A route with no length is already finished.
  static RouteProgress along(TripRoute route, Coordinates position) {
    final length = PolylineMath.lengthMeters(route.points);
    if (length <= 0) {
      return const RouteProgress(
        fraction: 1,
        remainingMeters: 0,
        remaining: Duration.zero,
      );
    }
    final travelled = PolylineMath.distanceAlong(route.points, position);
    final fraction = (travelled / length).clamp(0.0, 1.0);
    return RouteProgress(
      fraction: fraction,
      remainingMeters: length * (1 - fraction),
      remaining: Duration(
        milliseconds: (route.durationSeconds * 1000 * (1 - fraction)).round(),
      ),
    );
  }

  /// Whole minutes to show for [remaining]: rounded up, never below 1.
  static int displayMinutes(Duration remaining) =>
      math.max(1, (remaining.inMilliseconds + 59999) ~/ 60000);
}
