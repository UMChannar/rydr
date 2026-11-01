import 'package:rydr/features/auth/domain/entities/country.dart';

sealed class PhoneEntryEvent {
  const PhoneEntryEvent();
}

final class PhoneNumberChanged extends PhoneEntryEvent {
  const PhoneNumberChanged(this.value);

  final String value;
}

final class CountryChanged extends PhoneEntryEvent {
  const CountryChanged(this.country);

  final Country country;
}

final class PhoneSubmitted extends PhoneEntryEvent {
  const PhoneSubmitted();
}
