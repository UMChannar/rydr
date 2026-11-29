import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// A ride the rider requested, as the backend knows it. [fare] is in paisa.
final class Ride extends Equatable {
  const Ride({
    required this.id,
    required this.riderId,
    required this.status,
    this.cancelReason,
    this.driverId,
    required this.pickup,
    required this.dropoff,
    required this.rideType,
    required this.route,
    required this.fare,
    required this.paymentMethod,
    required this.requestedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.driverReview,
    this.tip = 0,
  });

  final String id;

  /// The signed-in user who requested the ride.
  final String riderId;
  final RideStatus status;
  final CancelReason? cancelReason;

  /// The driver who accepted the ride; null until then.
  final String? driverId;
  final Place pickup;
  final Place dropoff;
  final RideType rideType;
  final TripRoute route;
  final FareBreakdown fare;
  final PaymentMethod paymentMethod;

  /// When the rider confirmed, in UTC.
  final DateTime requestedAt;

  /// When the driver reached the pickup, the trip began and the trip ended, in
  /// UTC; null until each happens.
  final DateTime? arrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;

  /// The rider's rating of the driver; null until given. Set once.
  final DriverReview? driverReview;

  /// What the rider added for the driver, in paisa. Nothing is charged.
  final int tip;

  /// The fare after any promo plus the tip, in paisa.
  int get totalPaid => fare.total + tip;

  @override
  List<Object?> get props => [
    id,
    riderId,
    status,
    cancelReason,
    driverId,
    pickup,
    dropoff,
    rideType,
    route,
    fare,
    paymentMethod,
    requestedAt,
    arrivedAt,
    startedAt,
    completedAt,
    driverReview,
    tip,
  ];

  /// Keeps only what is safe to log: the rider, trip and payment are personal data.
  @override
  String toString() => 'Ride(${status.name})';
}
