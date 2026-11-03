import 'dart:math' as math;

import 'package:rydr/core/services/coordinates.dart';

abstract final class GeoMath {
  static const double _earthRadiusMeters = 6371008.8;

  static double _rad(double degrees) => degrees * math.pi / 180;
  static double _deg(double radians) => radians * 180 / math.pi;

  /// Great-circle distance (haversine).
  static double distanceMeters(Coordinates a, Coordinates b) {
    final dLat = _rad(b.latitude - a.latitude);
    final dLng = _rad(b.longitude - a.longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(a.latitude)) *
            math.cos(_rad(b.latitude)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * _earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
  }

  /// The point [meters] away from [origin] heading [bearingDegrees]
  /// (0 = north, 90 = east).
  static Coordinates offset(
    Coordinates origin,
    double meters,
    double bearingDegrees,
  ) {
    final angular = meters / _earthRadiusMeters;
    final bearing = _rad(bearingDegrees);
    final lat1 = _rad(origin.latitude);
    final lng1 = _rad(origin.longitude);
    final lat2 = math.asin(
      math.sin(lat1) * math.cos(angular) +
          math.cos(lat1) * math.sin(angular) * math.cos(bearing),
    );
    final lng2 =
        lng1 +
        math.atan2(
          math.sin(bearing) * math.sin(angular) * math.cos(lat1),
          math.cos(angular) - math.sin(lat1) * math.sin(lat2),
        );
    final lng = ((_deg(lng2) + 540) % 360) - 180;
    return Coordinates(_deg(lat2).clamp(-90.0, 90.0), lng);
  }

  /// Initial bearing from [from] to [to], normalised to 0..360.
  static double bearingDegrees(Coordinates from, Coordinates to) {
    final lat1 = _rad(from.latitude);
    final lat2 = _rad(to.latitude);
    final dLng = _rad(to.longitude - from.longitude);
    final y = math.sin(dLng) * math.cos(lat2);
    final x =
        math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }
}
