import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/rider_home/data/models/nearby_driver_model.dart';

/// Firebase swap: a Firestore geohash range query on `drivers` around
/// [center], filtered by `isOnline == true`.
abstract interface class NearbyDriversRemoteDataSource {
  /// Emits the current drivers on listen, then again after every change.
  Stream<List<NearbyDriverModel>> watchNearbyDrivers(Coordinates center);
}
