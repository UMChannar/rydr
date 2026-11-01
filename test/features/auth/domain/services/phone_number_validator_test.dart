import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/services/phone_number_validator.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';

void main() {
  const validator = PhoneNumberValidator();

  PhoneNumberError? errorOf(String input, country) =>
      switch (validator.validate(input, country)) {
        PhoneInvalid(:final error) => error,
        PhoneValid() => null,
      };

  for (final country in Countries.all) {
    group(country.isoCode, () {
      final valid = country.exampleNumber;

      test('accepts the example number', () {
        final result = validator.validate(valid, country);

        expect(result, isA<PhoneValid>());
        expect((result as PhoneValid).number.e164, '${country.dialCode}$valid');
      });

      test('empty', () {
        expect(errorOf('', country), PhoneNumberError.empty);
        expect(errorOf(' - () ', country), PhoneNumberError.empty);
      });

      test('invalid characters', () {
        expect(
          errorOf('${valid}a', country),
          PhoneNumberError.invalidCharacters,
        );
        expect(errorOf('+$valid', country), PhoneNumberError.invalidCharacters);
      });

      test('too short', () {
        final short = valid.substring(0, country.minLength - 1);
        expect(errorOf(short, country), PhoneNumberError.tooShort);
      });

      test('too long', () {
        expect(errorOf('${valid}1', country), PhoneNumberError.tooLong);
      });

      test('accepts one leading trunk zero', () {
        final result = validator.validate('0$valid', country);

        expect((result as PhoneValid).number.nationalNumber, valid);
      });

      test('a trunk zero does not count towards the length', () {
        final short = '0${valid.substring(0, country.minLength - 1)}';
        expect(errorOf(short, country), PhoneNumberError.tooShort);
      });
    });
  }

  test('ignores spaces, dashes and brackets', () {
    final result = validator.validate('(300) 123-4567', Countries.pakistan);

    expect((result as PhoneValid).number.nationalNumber, '3001234567');
  });

  test('only one trunk zero is stripped', () {
    final result = validator.validate('00123456789', Countries.pakistan);

    expect((result as PhoneValid).number.nationalNumber, '0123456789');
  });
}
