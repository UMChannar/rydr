import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';

abstract interface class RouteRepository {
  /// The driving route from [from] to [to], or null when none exists.
  Future<Result<TripRoute?>> getRoute(Coordinates from, Coordinates to);
}
