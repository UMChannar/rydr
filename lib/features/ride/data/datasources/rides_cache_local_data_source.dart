import 'package:rydr/features/ride/data/models/ride_model.dart';

/// SQLite `rides_cache`: the signed-in user's trip history, kept so lists open
/// at once. Methods throw CacheException.
abstract interface class RidesCacheLocalDataSource {
  /// The rides [riderId] requested, newest `requestedAt` first, on listen and
  /// after every change.
  Stream<List<RideModel>> watchRiderRides(String riderId);

  /// The rides [driverId] served, newest `requestedAt` first.
  Stream<List<RideModel>> watchDriverRides(String driverId);

  /// Null while the ride is not cached.
  Stream<RideModel?> watchRide(String id);

  /// Swaps every cached ride of [riderId] for [rides] in one transaction.
  Future<void> replaceRiderRides(String riderId, List<RideModel> rides);

  /// Swaps every cached ride of [driverId] for [rides] in one transaction.
  Future<void> replaceDriverRides(String driverId, List<RideModel> rides);

  Future<void> upsert(RideModel ride);
}
