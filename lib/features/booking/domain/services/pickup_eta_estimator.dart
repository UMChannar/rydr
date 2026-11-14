import 'dart:math' as math;

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

/// Estimates how long the nearest driver of a ride type needs to reach the
/// pickup: straight-line distance, stretched for roads, at a typical speed.
class PickupEtaEstimator {
  const PickupEtaEstimator();

  /// Roads are longer than the straight line between two points.
  static const double roadFactor = 1.3;
  static const double bikeKmh = 25;
  static const double carKmh = 20;

  /// Null when [drivers] has none of [type].
  Duration? estimate({
    required Coordinates pickup,
    required RideType type,
    required Iterable<NearbyDriver> drivers,
  }) {
    double? nearest;
    for (final driver in drivers) {
      if (driver.rideType != type) continue;
      final meters = GeoMath.distanceMeters(pickup, driver.position);
      if (nearest == null || meters < nearest) nearest = meters;
    }
    if (nearest == null) return null;
    return _durationFor(nearest, type);
  }

  /// How long a driver of [type] needs to get from [from] to [to], by the same
  /// rule as [estimate].
  Duration etaFor({
    required Coordinates from,
    required Coordinates to,
    required RideType type,
  }) => _durationFor(GeoMath.distanceMeters(from, to), type);

  Duration _durationFor(double meters, RideType type) {
    final kmh = type == RideType.bike ? bikeKmh : carKmh;
    final seconds = meters * roadFactor / (kmh * 1000 / 3600);
    return Duration(minutes: math.max(1, (seconds / 60).ceil()));
  }
}
