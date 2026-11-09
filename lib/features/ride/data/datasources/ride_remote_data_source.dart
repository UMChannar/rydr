import 'package:rydr/features/ride/data/models/ride_model.dart';

/// Firebase swap: `rides/{id}`. [createRide] becomes a `set` on a doc whose id
/// the client chose (uuid v4) and [watchRide] its `snapshots()`.
abstract interface class RideRemoteDataSource {
  Future<void> createRide(RideModel ride);

  /// Emits the ride on listen and after every change to it, or null while the
  /// document does not exist.
  Stream<RideModel?> watchRide(String id);
}
