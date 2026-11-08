import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/models/trip_route_model.dart';

abstract interface class RouteRemoteDataSource {
  /// Null when no route connects the points. Throws [NetworkException] or
  /// [ServerException].
  Future<TripRouteModel?> route(Coordinates from, Coordinates to);
}
