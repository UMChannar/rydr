import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';

sealed class ProfileFormEvent {
  const ProfileFormEvent();
}

/// Starts the form from the stored profile.
final class ProfileFormStarted extends ProfileFormEvent {
  const ProfileFormStarted(this.profile);

  final UserProfile profile;
}

final class ProfileFieldChanged extends ProfileFormEvent {
  const ProfileFieldChanged(this.field, this.value);

  final ProfileField field;
  final String value;
}

final class ProfileRideTypeSelected extends ProfileFormEvent {
  const ProfileRideTypeSelected(this.rideType);

  final RideType rideType;
}

final class ProfileVehicleColorSelected extends ProfileFormEvent {
  const ProfileVehicleColorSelected(this.color);

  final VehicleColor color;
}

final class ProfilePhotoRequested extends ProfileFormEvent {
  const ProfilePhotoRequested(this.source);

  final PhotoSource source;
}

/// The driver pressed "Next" on the personal step.
final class ProfilePersonalStepSubmitted extends ProfileFormEvent {
  const ProfilePersonalStepSubmitted();
}

final class ProfileStepBackRequested extends ProfileFormEvent {
  const ProfileStepBackRequested();
}

final class ProfileFormSubmitted extends ProfileFormEvent {
  const ProfileFormSubmitted();
}
