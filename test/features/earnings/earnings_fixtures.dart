import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../ride/ride_fixtures.dart';

FareBreakdown fareOf(int total) => FareBreakdown(
  baseFare: total,
  distanceCharge: 0,
  timeCharge: 0,
  subtotal: total,
  minimumApplied: false,
  fare: total,
  discount: 0,
  total: total,
);

/// A trip of [sampleRide]'s route. [completedAtLocal] is a local time.
Ride tripOf({
  String id = 'trip',
  RideStatus status = RideStatus.completed,
  DateTime? completedAtLocal,
  int total = 52000,
  int tip = 0,
  int? stars,
}) => Ride(
  id: id,
  riderId: sampleRide.riderId,
  status: status,
  driverId: 'driver-1',
  pickup: sampleRide.pickup,
  dropoff: sampleRide.dropoff,
  rideType: sampleRide.rideType,
  route: sampleRide.route,
  fare: fareOf(total),
  paymentMethod: sampleRide.paymentMethod,
  requestedAt: sampleRide.requestedAt,
  completedAt: completedAtLocal?.toUtc(),
  driverReview: stars == null
      ? null
      : DriverReview(stars: stars, ratedAt: sampleRide.requestedAt),
  tip: tip,
);

/// A session between two local times; a null [endLocal] leaves it open.
OnlineSession sessionOf(DateTime startLocal, [DateTime? endLocal]) =>
    OnlineSession(start: startLocal.toUtc(), end: endLocal?.toUtc());
