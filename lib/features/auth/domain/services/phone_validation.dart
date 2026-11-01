import 'package:rydr/features/auth/domain/entities/phone_number.dart';

enum PhoneNumberError { empty, invalidCharacters, tooShort, tooLong }

sealed class PhoneValidation {
  const PhoneValidation();
}

final class PhoneValid extends PhoneValidation {
  const PhoneValid(this.number);

  final PhoneNumber number;
}

final class PhoneInvalid extends PhoneValidation {
  const PhoneInvalid(this.error);

  final PhoneNumberError error;
}
