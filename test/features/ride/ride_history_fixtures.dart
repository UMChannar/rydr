import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import 'ride_fixtures.dart';

/// A [sampleRide] document with its own id, owner and request time.
RideModel historyModel({
  String id = 'ride-1',
  String riderId = sampleRiderId,
  String? driverId = 'driver-1',
  int requestedAtMs = 1000,
  RideStatus status = RideStatus.completed,
  DriverReviewModel? review,
  int tip = 0,
}) {
  final base = RideModel.fromEntity(sampleRide);
  return RideModel(
    id: id,
    riderId: riderId,
    status: status,
    driverId: driverId,
    pickup: base.pickup,
    dropoff: base.dropoff,
    rideType: base.rideType,
    route: base.route,
    fare: base.fare,
    paymentMethod: base.paymentMethod,
    requestedAtMs: requestedAtMs,
    completedAtMs: status == RideStatus.completed
        ? requestedAtMs + 60000
        : null,
    driverReview: review,
    tip: tip,
  );
}
