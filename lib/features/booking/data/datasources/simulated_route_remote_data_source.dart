import 'dart:math' as math;

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/data/datasources/route_remote_data_source.dart';
import 'package:rydr/features/booking/data/models/trip_route_model.dart';

/// Demo-mode route: an L-shaped path (first along the pickup's latitude, then
/// along the drop-off's longitude) with a point about every 50 m, driven at
/// 30 km/h. It needs no network.
class SimulatedRouteRemoteDataSource implements RouteRemoteDataSource {
  const SimulatedRouteRemoteDataSource({
    this.latency = const Duration(milliseconds: 400),
  });

  static const double stepMeters = 50;
  static const double speedKmh = 30;

  final Duration latency;

  @override
  Future<TripRouteModel?> route(Coordinates from, Coordinates to) async {
    await Future<void>.delayed(latency);
    final corner = Coordinates(from.latitude, to.longitude);
    final points = <Coordinates>[
      from,
      ..._leg(from, corner),
      ..._leg(corner, to),
    ];
    var meters = 0.0;
    for (var i = 1; i < points.length; i++) {
      meters += GeoMath.distanceMeters(points[i - 1], points[i]);
    }
    return TripRouteModel(
      distanceMeters: meters.round(),
      durationSeconds: (meters / (speedKmh * 1000 / 3600)).round(),
      points: points,
    );
  }

  /// The points after [a] up to and including [b].
  static List<Coordinates> _leg(Coordinates a, Coordinates b) {
    final steps = math.max(
      1,
      (GeoMath.distanceMeters(a, b) / stepMeters).ceil(),
    );
    return [
      for (var i = 1; i < steps; i++)
        Coordinates(
          a.latitude + (b.latitude - a.latitude) * i / steps,
          a.longitude + (b.longitude - a.longitude) * i / steps,
        ),
      b,
    ];
  }
}
