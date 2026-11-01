import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/auth/domain/services/phone_number_validator.dart';
import 'package:rydr/features/auth/domain/services/phone_validation.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_event.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_state.dart';

class PhoneEntryBloc extends Bloc<PhoneEntryEvent, PhoneEntryState> {
  PhoneEntryBloc({
    required this._sendOtp,
    required this._validator,
  }) : super(const PhoneEntryState()) {
    on<PhoneNumberChanged>(_onNumberChanged);
    on<CountryChanged>(_onCountryChanged);
    on<PhoneSubmitted>(_onSubmitted, transformer: droppable());
  }

  final SendOtp _sendOtp;
  final PhoneNumberValidator _validator;

  void _onNumberChanged(
    PhoneNumberChanged event,
    Emitter<PhoneEntryState> emit,
  ) {
    if (state.isSubmitting) return;
    emit(
      _revalidated(
        state.copyWith(
          input: event.value,
          status: PhoneEntryStatus.initial,
          clearFailure: true,
        ),
      ),
    );
  }

  void _onCountryChanged(
    CountryChanged event,
    Emitter<PhoneEntryState> emit,
  ) {
    if (state.isSubmitting) return;
    emit(
      _revalidated(
        state.copyWith(
          country: event.country,
          status: PhoneEntryStatus.initial,
          clearFailure: true,
        ),
      ),
    );
  }

  Future<void> _onSubmitted(
    PhoneSubmitted event,
    Emitter<PhoneEntryState> emit,
  ) async {
    final validation = _validator.validate(state.input, state.country);
    switch (validation) {
      case PhoneInvalid(:final error):
        emit(state.copyWith(inputError: error, showErrors: true));
      case PhoneValid(:final number):
        emit(
          state.copyWith(
            status: PhoneEntryStatus.loading,
            clearInputError: true,
            clearFailure: true,
          ),
        );
        final result = await _sendOtp(number);
        emit(switch (result) {
          Ok() => state.copyWith(status: PhoneEntryStatus.success),
          Err(:final failure) => state.copyWith(
            status: PhoneEntryStatus.failure,
            failure: failure,
          ),
        });
    }
  }

  PhoneEntryState _revalidated(PhoneEntryState next) {
    if (!next.showErrors) return next;
    return switch (_validator.validate(next.input, next.country)) {
      PhoneInvalid(:final error) => next.copyWith(inputError: error),
      PhoneValid() => next.copyWith(clearInputError: true),
    };
  }
}
