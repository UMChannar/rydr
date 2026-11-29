import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';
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

  /// Stores the rider's [review] and [tip] on a completed ride that has no
  /// review yet; throws ServerException when missing, not completed or already
  /// rated. Firebase swap: a rider-only update of just these two fields.
  Future<RideModel> setDriverReview(
    String id, {
    required DriverReviewModel review,
    required int tip,
  });

  /// Stores the driver's anonymous [review] once, on a completed ride that
  /// [driverId] served; throws ServerException otherwise. Firebase swap:
  /// create-only `riderRatings/{id}`, which the rider can never read.
  Future<void> setRiderReview(
    String id, {
    required String driverId,
    required RiderReviewModel review,
  });

  /// The history rides [riderId] requested (completed or cancelled, see
  /// [RideStatus.showsInHistory]), newest `requestedAt` first, at most [limit].
  /// Firebase swap: `rides where riderId == X && status in [...] order by
  /// requestedAt desc limit N`.
  Future<List<RideModel>> fetchRiderHistory(String riderId, {int limit = 100});

  /// The same for the rides [driverId] served; filters on `driverId`.
  Future<List<RideModel>> fetchDriverHistory(
    String driverId, {
    int limit = 100,
  });

  /// Emits the ride on listen and after every change to it, or null while the
  /// document does not exist.
  Stream<RideModel?> watchRide(String id);

  /// Emits the `requested` rides of [rideType] whose pickup is within
  /// [radiusMeters] of [center], oldest first, on listen and after every
  /// change. Firebase swap: `rides where status == 'requested' && rideType ==
  /// X && pickup.geohash in ranges`, filtered by distance on the device.
  Stream<List<RideModel>> watchOpenRequests({
    required Coordinates center,
    required RideType rideType,
    required double radiusMeters,
  });
}
