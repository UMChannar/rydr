import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// Past rides (completed or cancelled), read cache-first: the saved copy is
/// emitted at once when there is one, then refreshed from the backend.
abstract interface class RideHistoryRepository {
  /// The rides [riderId] requested, newest first. Nothing is emitted while the
  /// cache is empty until the backend answers.
  Stream<Result<List<Ride>>> watchRiderTrips(String riderId);

  /// The rides [driverId] served, newest first.
  Stream<Result<List<Ride>>> watchDriverTrips(String driverId);

  /// One past ride; null when no such ride exists.
  Stream<Result<Ride?>> watchTrip(String rideId);
}
