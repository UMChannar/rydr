import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver_params.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider_params.dart';

abstract interface class RideRepository {
  /// Creates a ride in the `requested` status and returns it.
  Future<Result<Ride>> requestRide(RideRequest request);

  /// Validates the lifecycle move and atomically updates the current status.
  /// A reason is accepted only for rider or driver cancellations, and a
  /// [driverId] only (and always) when moving to `accepted`.
  Future<Result<Ride>> changeStatus(
    String rideId,
    RideStatus to, {
    CancelReason? reason,
    String? driverId,
  });

  /// Emits the ride on listen and after every change, or null while no ride
  /// has that [id].
  Stream<Result<Ride?>> watchRide(String id);

  /// Emits the `requested` rides matching [query], oldest first, on listen and
  /// after every change.
  Stream<Result<List<Ride>>> watchOpenRequests(OpenRideRequestsQuery query);

  /// Stores the rider's rating and tip once, on a completed ride, and returns
  /// the updated ride. Invalid or repeated ratings give a ValidationFailure.
  Future<Result<Ride>> rateDriver(RateDriverParams params);

  /// Stores the driver's anonymous rating of the rider once, on a completed
  /// ride the driver served.
  Future<Result<void>> rateRider(RateRiderParams params);
}
