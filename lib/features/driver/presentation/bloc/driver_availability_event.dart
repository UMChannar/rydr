import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';

sealed class DriverAvailabilityEvent extends Equatable {
  const DriverAvailabilityEvent();

  @override
  List<Object?> get props => [];
}

/// Going online or offline. Both run in one restartable handler, so going
/// offline cancels the position stream that going online started.
sealed class DriverAvailabilityToggleEvent extends DriverAvailabilityEvent {
  const DriverAvailabilityToggleEvent();
}

final class DriverOnlineRequested extends DriverAvailabilityToggleEvent {
  const DriverOnlineRequested(this.driverId, this.rideType);

  final String driverId;
  final RideType rideType;

  @override
  List<Object?> get props => [driverId, rideType];
}

final class DriverOfflineRequested extends DriverAvailabilityToggleEvent {
  const DriverOfflineRequested();
}

final class DriverLocationSettingsRequested extends DriverAvailabilityEvent {
  const DriverLocationSettingsRequested(this.target);

  final LocationSettingsTarget target;

  @override
  List<Object?> get props => [target];
}
