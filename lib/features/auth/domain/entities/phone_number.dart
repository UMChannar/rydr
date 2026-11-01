import 'package:equatable/equatable.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';

class PhoneNumber extends Equatable {
  const PhoneNumber({required this.country, required this.nationalNumber});

  final Country country;

  /// Digits only, without the trunk zero.
  final String nationalNumber;

  String get e164 => '${country.dialCode}$nationalNumber';

  /// `+92 300 123 4567`: groups of 3, 3 and the rest. Plain when too short.
  String get formatted {
    if (nationalNumber.length < 7) return e164;
    final a = nationalNumber.substring(0, 3);
    final b = nationalNumber.substring(3, 6);
    final rest = nationalNumber.substring(6);
    return '${country.dialCode} $a $b $rest';
  }

  @override
  List<Object?> get props => [country, nationalNumber];
}
