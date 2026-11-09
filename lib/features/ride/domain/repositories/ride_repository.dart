import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';

abstract interface class RideRepository {
  /// Creates a ride in the `requested` status and returns it.
  Future<Result<Ride>> requestRide(RideRequest request);

  /// Emits the ride on listen and after every change, or null while no ride
  /// has that [id].
  Stream<Result<Ride?>> watchRide(String id);
}
