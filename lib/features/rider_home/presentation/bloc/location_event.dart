import 'package:equatable/equatable.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';

sealed class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

/// Checks the permission and device switch, and follows the position while
/// allowed. Never shows the system dialog.
final class LocationCheckRequested extends LocationEvent {
  const LocationCheckRequested();
}

/// Shows the system permission dialog.
final class LocationPermissionRequested extends LocationEvent {
  const LocationPermissionRequested();
}

final class LocationSettingsRequested extends LocationEvent {
  const LocationSettingsRequested(this.target);

  final LocationSettingsTarget target;

  @override
  List<Object?> get props => [target];
}

final class LocationPromptDismissed extends LocationEvent {
  const LocationPromptDismissed();
}

final class LocationPromptReopened extends LocationEvent {
  const LocationPromptReopened();
}
