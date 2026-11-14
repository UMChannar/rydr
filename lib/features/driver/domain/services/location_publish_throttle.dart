import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';

/// Decides when an online driver's position is worth writing again: at least
/// [minInterval] after the last write and [minDistanceMeters] away from it.
class LocationPublishThrottle {
  const LocationPublishThrottle();

  static const minInterval = Duration(seconds: 5);
  static const minDistanceMeters = 20.0;

  bool shouldPublish({
    Coordinates? last,
    DateTime? lastAt,
    required Coordinates next,
    required DateTime now,
  }) {
    if (last == null || lastAt == null) return true;
    return now.difference(lastAt) >= minInterval &&
        GeoMath.distanceMeters(last, next) >= minDistanceMeters;
  }
}
