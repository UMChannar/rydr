import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

/// Picks the driver who should get a ride request.
class DriverMatcher {
  const DriverMatcher();

  static const maxPickupDistanceMeters = 5000.0;

  /// The nearest driver of [rideType] within [maxPickupDistanceMeters] of
  /// [pickup], or null. [drivers] are already online drivers (the geohash
  /// query contract). A tie goes to the smaller id, so the result is stable.
  NearbyDriver? match({
    required Coordinates pickup,
    required RideType rideType,
    required Iterable<NearbyDriver> drivers,
  }) {
    NearbyDriver? best;
    var bestDistance = double.infinity;
    for (final driver in drivers) {
      if (driver.rideType != rideType) continue;
      final distance = GeoMath.distanceMeters(pickup, driver.position);
      if (distance > maxPickupDistanceMeters) continue;
      if (distance < bestDistance ||
          (distance == bestDistance && driver.id.compareTo(best!.id) < 0)) {
        best = driver;
        bestDistance = distance;
      }
    }
    return best;
  }
}
