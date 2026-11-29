import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../earnings/earnings_fixtures.dart';

/// A trip of the shared sample ride with its own drop-off and ride type.
/// [completedAtLocal] is a local time.
Ride riderTripOf({
  String id = 'trip',
  RideStatus status = RideStatus.completed,
  DateTime? completedAtLocal,
  int total = 52000,
  int tip = 0,
  RideType rideType = RideType.economy,
  Place? dropoff,
}) {
  final base = tripOf(
    id: id,
    status: status,
    completedAtLocal: completedAtLocal,
    total: total,
    tip: tip,
  );
  return Ride(
    id: base.id,
    riderId: base.riderId,
    status: base.status,
    driverId: base.driverId,
    pickup: base.pickup,
    dropoff: dropoff ?? base.dropoff,
    rideType: rideType,
    route: base.route,
    fare: base.fare,
    paymentMethod: base.paymentMethod,
    requestedAt: base.requestedAt,
    completedAt: base.completedAt,
    tip: base.tip,
  );
}
