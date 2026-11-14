import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

sealed class DriverTrackingEvent extends Equatable {
  const DriverTrackingEvent();
}

/// Starts (or restarts) following [driverId]: their card, unless
/// [loadProfile] is false, and their live position. [pickup] and [rideType]
/// turn the position into an arrival estimate.
final class DriverTrackingStarted extends DriverTrackingEvent {
  const DriverTrackingStarted({
    required this.driverId,
    required this.pickup,
    required this.rideType,
    this.loadProfile = true,
  });

  final String driverId;
  final Coordinates pickup;
  final RideType rideType;
  final bool loadProfile;

  @override
  List<Object?> get props => [driverId, pickup, rideType, loadProfile];

  @override
  String toString() => 'DriverTrackingStarted(redacted)';
}
