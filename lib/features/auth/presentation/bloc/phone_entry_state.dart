import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';

enum PhoneEntryStatus { initial, loading, success, failure }

final class PhoneEntryState extends Equatable {
  const PhoneEntryState({
    this.country = Countries.defaultCountry,
    this.input = '',
    this.inputError,
    this.showErrors = false,
    this.status = PhoneEntryStatus.initial,
    this.failure,
  });

  final Country country;
  final String input;
  final PhoneNumberError? inputError;

  /// Set after the first submit; from then on the input re-validates live.
  final bool showErrors;
  final PhoneEntryStatus status;
  final Failure? failure;

  bool get isSubmitting => status == PhoneEntryStatus.loading;

  bool get canSubmit => input.isNotEmpty && !isSubmitting;

  PhoneEntryState copyWith({
    Country? country,
    String? input,
    PhoneNumberError? inputError,
    bool clearInputError = false,
    bool? showErrors,
    PhoneEntryStatus? status,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return PhoneEntryState(
      country: country ?? this.country,
      input: input ?? this.input,
      inputError: clearInputError ? null : inputError ?? this.inputError,
      showErrors: showErrors ?? this.showErrors,
      status: status ?? this.status,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    country,
    input,
    inputError,
    showErrors,
    status,
    failure,
  ];
}
