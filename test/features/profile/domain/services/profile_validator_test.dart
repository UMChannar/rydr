import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field_error.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';

import '../../profile_fixtures.dart';

void main() {
  const validator = ProfileValidator();

  final cases = <(ProfileField, String, ProfileFieldError?)>[
    // name
    (ProfileField.name, '', ProfileFieldError.required),
    (ProfileField.name, '   ', ProfileFieldError.required),
    (ProfileField.name, 'A', ProfileFieldError.tooShort),
    (ProfileField.name, 'A' * 51, ProfileFieldError.tooLong),
    (ProfileField.name, '1abc', ProfileFieldError.invalid),
    (ProfileField.name, 'Sara@Ahmed', ProfileFieldError.invalid),
    (ProfileField.name, 'Sara Ahmed', null),
    (ProfileField.name, "  Mary-Jane  O'Neil Jr.  ", null),
    (ProfileField.name, 'علی احمد', null),
    (ProfileField.name, 'A' * 50, null),
    // email
    (ProfileField.email, '', null),
    (ProfileField.email, '  ', null),
    (ProfileField.email, 'sara', ProfileFieldError.invalid),
    (ProfileField.email, 'sara@x', ProfileFieldError.invalid),
    (ProfileField.email, 'sara@x.c', ProfileFieldError.invalid),
    (ProfileField.email, 'sa ra@x.com', ProfileFieldError.invalid),
    (ProfileField.email, '${'a' * 250}@x.com', ProfileFieldError.tooLong),
    (ProfileField.email, 'sara@example.com', null),
    // cnic
    (ProfileField.cnic, '', ProfileFieldError.required),
    (ProfileField.cnic, '61101-4829173-', ProfileFieldError.invalid),
    (ProfileField.cnic, '6110148291735123', ProfileFieldError.invalid),
    (ProfileField.cnic, '61101-48291ab-5', ProfileFieldError.invalid),
    (ProfileField.cnic, '61101-4829173-5', null),
    (ProfileField.cnic, '6110148291735', null),
    (ProfileField.cnic, '61101 4829173 5', null),
    // licence
    (ProfileField.licence, '', ProfileFieldError.required),
    (ProfileField.licence, 'ab1', ProfileFieldError.tooShort),
    (ProfileField.licence, 'A' * 21, ProfileFieldError.tooLong),
    (ProfileField.licence, 'ICT_2019', ProfileFieldError.invalid),
    (ProfileField.licence, 'ict-2019-88214', null),
    (ProfileField.licence, 'AB12/34', null),
    // vehicle make and model
    (ProfileField.vehicleMake, '', ProfileFieldError.required),
    (ProfileField.vehicleMake, 'T' * 31, ProfileFieldError.tooLong),
    (ProfileField.vehicleMake, 'Toyota', null),
    (ProfileField.vehicleModel, ' ', ProfileFieldError.required),
    (ProfileField.vehicleModel, 'C' * 31, ProfileFieldError.tooLong),
    (ProfileField.vehicleModel, 'Corolla', null),
    // plate
    (ProfileField.plate, '', ProfileFieldError.required),
    (ProfileField.plate, 'A', ProfileFieldError.tooShort),
    (ProfileField.plate, 'A' * 13, ProfileFieldError.tooLong),
    (ProfileField.plate, 'LEB#4821', ProfileFieldError.invalid),
    (ProfileField.plate, 'LEB 4821', null),
    (ProfileField.plate, 'leb   4821', null),
  ];

  group('validateField', () {
    for (final (field, value, expected) in cases) {
      test('$field "$value" -> $expected', () {
        expect(validator.validateField(field, value), expected);
      });
    }
  });

  group('validate', () {
    test('a valid rider draft has no errors', () {
      expect(
        validator.validate(
          validRiderDraft,
          fields: ProfileValidator.riderFields,
        ),
        isEmpty,
      );
    });

    test('only the requested fields are checked', () {
      const draft = ProfileDraft(role: UserRole.driver, name: 'Imran');

      final errors = validator.validate(
        draft,
        fields: ProfileValidator.driverPersonalFields,
      );

      expect(errors.keys, {ProfileField.cnic, ProfileField.licence});
      expect(errors[ProfileField.cnic], ProfileFieldError.required);
    });

    test('a valid driver draft has no errors', () {
      expect(
        validator.validate(
          validDriverDraft,
          fields: validator.fieldsFor(UserRole.driver),
        ),
        isEmpty,
      );
    });
  });

  group('fieldsFor', () {
    test('rider checks name and email', () {
      expect(validator.fieldsFor(UserRole.rider), {
        ProfileField.name,
        ProfileField.email,
      });
    });

    test('driver checks personal and vehicle fields but not email', () {
      expect(validator.fieldsFor(UserRole.driver), {
        ProfileField.name,
        ProfileField.cnic,
        ProfileField.licence,
        ProfileField.vehicleMake,
        ProfileField.vehicleModel,
        ProfileField.plate,
      });
    });
  });

  group('normalize', () {
    test('trims, collapses, formats and uppercases', () {
      const draft = ProfileDraft(
        role: UserRole.driver,
        name: '  Imran   Khalid ',
        email: ' a@b.co ',
        cnic: '6110148291735',
        licenceNumber: ' ict-2019 ',
        vehicleMake: ' Toyota ',
        vehicleModel: ' Corolla ',
        plate: ' leb   4821 ',
      );

      final result = validator.normalize(draft);

      expect(result.name, 'Imran Khalid');
      expect(result.email, 'a@b.co');
      expect(result.cnic, '61101-4829173-5');
      expect(result.licenceNumber, 'ICT-2019');
      expect(result.vehicleMake, 'Toyota');
      expect(result.vehicleModel, 'Corolla');
      expect(result.plate, 'LEB 4821');
    });

    test('an unformattable cnic is only trimmed', () {
      final result = validator.normalize(const ProfileDraft(cnic: ' 123 '));

      expect(result.cnic, '123');
    });
  });
}
