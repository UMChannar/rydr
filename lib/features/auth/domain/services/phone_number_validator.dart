import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';

class PhoneNumberValidator {
  const PhoneNumberValidator();

  static final _separators = RegExp(r'[\s\-()]');
  static final _nonDigit = RegExp(r'\D');

  PhoneValidation validate(String input, Country country) {
    final cleaned = input.replaceAll(_separators, '');
    if (cleaned.isEmpty) return const PhoneInvalid(PhoneNumberError.empty);
    if (_nonDigit.hasMatch(cleaned)) {
      return const PhoneInvalid(PhoneNumberError.invalidCharacters);
    }
    final national = cleaned.startsWith('0') ? cleaned.substring(1) : cleaned;
    if (national.length < country.minLength) {
      return const PhoneInvalid(PhoneNumberError.tooShort);
    }
    if (national.length > country.maxLength) {
      return const PhoneInvalid(PhoneNumberError.tooLong);
    }
    return PhoneValid(PhoneNumber(country: country, nationalNumber: national));
  }
}
