import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// What the rider confirmed: the trip, the ride type at its quoted fare, and
/// how they pay.
final class RideRequest extends Equatable {
  const RideRequest({
    required this.pickup,
    required this.dropoff,
    required this.rideType,
    required this.route,
    required this.fare,
    required this.paymentMethod,
  });

  final Place pickup;
  final Place dropoff;
  final RideType rideType;
  final TripRoute route;
  final FareBreakdown fare;
  final PaymentMethod paymentMethod;

  @override
  List<Object?> get props => [
    pickup,
    dropoff,
    rideType,
    route,
    fare,
    paymentMethod,
  ];

  /// Omits the trip on purpose: places are personal data.
  @override
  String toString() => 'RideRequest(redacted)';
}
