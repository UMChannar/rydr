import 'package:equatable/equatable.dart';

sealed class DriverTripEvent extends Equatable {
  const DriverTripEvent();

  @override
  List<Object?> get props => [];
}

/// Starts (or, after an error, restarts) following the ride [rideId].
final class DriverTripSubscriptionRequested extends DriverTripEvent {
  const DriverTripSubscriptionRequested(this.rideId);

  final String rideId;

  @override
  List<Object?> get props => [rideId];

  @override
  String toString() => 'DriverTripSubscriptionRequested(redacted)';
}

/// The ride was just accepted: set off for the pickup. Added by the bloc
/// itself, once per trip.
final class DriverTripHeadingRequested extends DriverTripEvent {
  const DriverTripHeadingRequested();
}

/// The driver tapped I've arrived at the pickup.
final class DriverArrivalConfirmed extends DriverTripEvent {
  const DriverArrivalConfirmed();
}

/// The driver slid to start the trip.
final class TripStartConfirmed extends DriverTripEvent {
  const TripStartConfirmed();
}

/// The driver tapped Complete trip.
final class TripCompletionConfirmed extends DriverTripEvent {
  const TripCompletionConfirmed();
}
