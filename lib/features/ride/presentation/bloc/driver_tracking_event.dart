import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

sealed class DriverTrackingEvent extends Equatable {
  const DriverTrackingEvent();
}

/// Starts (or restarts) following [driverId]: their card, unless
/// [loadProfile] is false, and their live position. [pickup] and [rideType]
/// turn the position into an arrival estimate; [tripRoute] is the pickup to
/// drop-off route the estimate to the drop-off is measured along.
final class DriverTrackingStarted extends DriverTrackingEvent {
  const DriverTrackingStarted({
    required this.driverId,
    required this.pickup,
    required this.rideType,
    required this.tripRoute,
    this.loadProfile = true,
  });

  final String driverId;
  final Coordinates pickup;
  final RideType rideType;
  final TripRoute tripRoute;
  final bool loadProfile;

  @override
  List<Object?> get props => [
    driverId,
    pickup,
    rideType,
    tripRoute,
    loadProfile,
  ];

  @override
  String toString() => 'DriverTrackingStarted(redacted)';
}

/// The driver's first position is known: fetch the road [from] it [to] the
/// pickup. Added by the bloc itself.
final class DriverTrackingApproachRequested extends DriverTrackingEvent {
  const DriverTrackingApproachRequested({required this.from, required this.to});

  final Coordinates from;
  final Coordinates to;

  @override
  List<Object?> get props => [from, to];

  @override
  String toString() => 'DriverTrackingApproachRequested(redacted)';
}
