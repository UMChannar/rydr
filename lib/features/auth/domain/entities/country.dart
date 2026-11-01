import 'package:equatable/equatable.dart';

class Country extends Equatable {
  const Country({
    required this.isoCode,
    required this.dialCode,
    required this.minLength,
    required this.maxLength,
    required this.exampleNumber,
  });

  final String isoCode;

  /// With the leading plus, e.g. `+92`.
  final String dialCode;
  final int minLength;
  final int maxLength;
  final String exampleNumber;

  /// Most digits a phone field should accept for [digits]: the national
  /// length, plus one when the user starts with the trunk prefix `0`
  /// (e.g. `0300 1234567`), which the validator strips.
  int maxInputLength(String digits) =>
      digits.startsWith('0') ? maxLength + 1 : maxLength;

  @override
  List<Object?> get props => [
    isoCode,
    dialCode,
    minLength,
    maxLength,
    exampleNumber,
  ];
}
