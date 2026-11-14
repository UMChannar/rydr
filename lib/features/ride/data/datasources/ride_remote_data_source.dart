import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// Firebase swap: `rides/{id}`. [createRide] becomes a `set` on a doc whose id
/// the client chose (uuid v4) and [watchRide] its `snapshots()`.
abstract interface class RideRemoteDataSource {
  Future<void> createRide(RideModel ride);

  Future<RideModel?> getRide(String id);

  /// Compares the stored status with [from] before writing; throws
  /// ServerException when missing or changed. Firebase swap: runTransaction
  /// on `rides/{id}`; it also sets `driverId` when one is given.
  Future<RideModel> updateStatus(
    String id, {
    required RideStatus from,
    required RideStatus to,
    CancelReason? cancelReason,
    String? driverId,
  });

  /// Emits the ride on listen and after every change to it, or null while the
  /// document does not exist.
  Stream<RideModel?> watchRide(String id);
}
