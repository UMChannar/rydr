import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

/// Validates and normalises the profile form. Pure rules, no state.
class ProfileValidator {
  const ProfileValidator();

  static const Set<ProfileField> riderFields = {
    ProfileField.name,
    ProfileField.email,
  };
  static const Set<ProfileField> driverPersonalFields = {
    ProfileField.name,
    ProfileField.cnic,
    ProfileField.licence,
  };
  static const Set<ProfileField> driverVehicleFields = {
    ProfileField.vehicleMake,
    ProfileField.vehicleModel,
    ProfileField.plate,
  };

  static final RegExp _nameChars = RegExp(
    r"^\p{L}[\p{L} .'-]*$",
    unicode: true,
  );
  static final RegExp _emailShape = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _cnicDigits = RegExp(r'^\d{13}$');
  static final RegExp _licenceChars = RegExp(r'^[A-Z0-9 /-]+$');
  static final RegExp _plateChars = RegExp(r'^[A-Z0-9 -]+$');
  static final RegExp _spaces = RegExp(r'\s+');

  /// Drivers do not give an email.
  Set<ProfileField> fieldsFor(UserRole role) => switch (role) {
    UserRole.rider => riderFields,
    UserRole.driver => {...driverPersonalFields, ...driverVehicleFields},
  };

  ProfileFieldError? validateField(ProfileField field, String value) {
    switch (field) {
      case ProfileField.name:
        final name = _normalizeName(value);
        if (name.isEmpty) return ProfileFieldError.required;
        if (name.length < 2) return ProfileFieldError.tooShort;
        if (name.length > 50) return ProfileFieldError.tooLong;
        return _nameChars.hasMatch(name) ? null : ProfileFieldError.invalid;
      case ProfileField.email:
        final email = value.trim();
        if (email.isEmpty) return null;
        if (email.length > 254) return ProfileFieldError.tooLong;
        return _emailShape.hasMatch(email) ? null : ProfileFieldError.invalid;
      case ProfileField.cnic:
        final digits = _stripCnic(value);
        if (digits.isEmpty) return ProfileFieldError.required;
        return _cnicDigits.hasMatch(digits) ? null : ProfileFieldError.invalid;
      case ProfileField.licence:
        final licence = _normalizeLicence(value);
        if (licence.isEmpty) return ProfileFieldError.required;
        if (licence.length < 4) return ProfileFieldError.tooShort;
        if (licence.length > 20) return ProfileFieldError.tooLong;
        return _licenceChars.hasMatch(licence)
            ? null
            : ProfileFieldError.invalid;
      case ProfileField.vehicleMake:
      case ProfileField.vehicleModel:
        final text = value.trim();
        if (text.isEmpty) return ProfileFieldError.required;
        return text.length > 30 ? ProfileFieldError.tooLong : null;
      case ProfileField.plate:
        final plate = _normalizePlate(value);
        if (plate.isEmpty) return ProfileFieldError.required;
        if (plate.length < 2) return ProfileFieldError.tooShort;
        if (plate.length > 12) return ProfileFieldError.tooLong;
        return _plateChars.hasMatch(plate) ? null : ProfileFieldError.invalid;
    }
  }

  Map<ProfileField, ProfileFieldError> validate(
    ProfileDraft draft, {
    required Set<ProfileField> fields,
  }) {
    final errors = <ProfileField, ProfileFieldError>{};
    for (final field in ProfileField.values) {
      if (!fields.contains(field)) continue;
      final error = validateField(field, _valueOf(draft, field));
      if (error != null) errors[field] = error;
    }
    return errors;
  }

  /// The form after trimming, casing and formatting. Safe to call on invalid
  /// input: values that cannot be formatted are only trimmed.
  ProfileDraft normalize(ProfileDraft draft) => draft.copyWith(
    name: _normalizeName(draft.name),
    email: draft.email.trim(),
    cnic: _normalizeCnic(draft.cnic),
    licenceNumber: _normalizeLicence(draft.licenceNumber),
    vehicleMake: draft.vehicleMake.trim(),
    vehicleModel: draft.vehicleModel.trim(),
    plate: _normalizePlate(draft.plate),
  );

  String _valueOf(ProfileDraft draft, ProfileField field) => switch (field) {
    ProfileField.name => draft.name,
    ProfileField.email => draft.email,
    ProfileField.cnic => draft.cnic,
    ProfileField.licence => draft.licenceNumber,
    ProfileField.vehicleMake => draft.vehicleMake,
    ProfileField.vehicleModel => draft.vehicleModel,
    ProfileField.plate => draft.plate,
  };

  String _normalizeName(String value) => value.trim().replaceAll(_spaces, ' ');

  String _stripCnic(String value) => value.replaceAll(RegExp(r'[-\s]'), '');

  String _normalizeCnic(String value) {
    final digits = _stripCnic(value);
    if (!_cnicDigits.hasMatch(digits)) return value.trim();
    return '${digits.substring(0, 5)}-${digits.substring(5, 12)}-'
        '${digits.substring(12)}';
  }

  String _normalizeLicence(String value) => value.trim().toUpperCase();

  String _normalizePlate(String value) =>
      value.trim().toUpperCase().replaceAll(_spaces, ' ');
}
