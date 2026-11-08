import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';

/// Decides whether two points are too close together to be worth a ride.
abstract final class TripLengthRule {
  /// Trips shorter than this (straight line) are not quoted.
  static const double minMeters = 100;

  static bool isTooShort(Coordinates a, Coordinates b) =>
      GeoMath.distanceMeters(a, b) < minMeters;
}
