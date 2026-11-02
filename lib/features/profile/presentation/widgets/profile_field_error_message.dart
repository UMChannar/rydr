import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';
import 'package:rydr/l10n/app_localizations.dart';

/// The inline message for [error] on [field]. Fields that have no separate
/// message per error reuse the closest one.
String profileFieldErrorMessage(
  AppLocalizations l10n,
  ProfileField field,
  ProfileFieldError error,
) {
  return switch (field) {
    ProfileField.name => switch (error) {
      ProfileFieldError.required => l10n.profileErrorNameRequired,
      ProfileFieldError.tooShort => l10n.profileErrorNameTooShort,
      ProfileFieldError.tooLong => l10n.profileErrorNameTooLong,
      ProfileFieldError.invalid => l10n.profileErrorNameInvalid,
    },
    ProfileField.email => l10n.profileErrorEmailInvalid,
    ProfileField.cnic => switch (error) {
      ProfileFieldError.required => l10n.profileErrorCnicRequired,
      _ => l10n.profileErrorCnicInvalid,
    },
    ProfileField.licence => switch (error) {
      ProfileFieldError.required => l10n.profileErrorLicenceRequired,
      _ => l10n.profileErrorLicenceInvalid,
    },
    ProfileField.vehicleMake => switch (error) {
      ProfileFieldError.required => l10n.vehicleErrorMakeRequired,
      _ => l10n.vehicleErrorTooLong,
    },
    ProfileField.vehicleModel => switch (error) {
      ProfileFieldError.required => l10n.vehicleErrorModelRequired,
      _ => l10n.vehicleErrorTooLong,
    },
    ProfileField.plate => switch (error) {
      ProfileFieldError.required => l10n.vehicleErrorPlateRequired,
      _ => l10n.vehicleErrorPlateInvalid,
    },
  };
}
