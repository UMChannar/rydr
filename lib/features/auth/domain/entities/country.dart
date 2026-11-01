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

  @override
  List<Object?> get props => [
    isoCode,
    dialCode,
    minLength,
    maxLength,
    exampleNumber,
  ];
}
