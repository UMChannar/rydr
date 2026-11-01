import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/domain/usecases/get_pending_otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp_params.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_event.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_state.dart';

class OtpVerifyBloc extends Bloc<OtpVerifyEvent, OtpVerifyState> {
  OtpVerifyBloc({
    required this._getPendingOtpChallenge,
    required this._verifyOtp,
    required this._sendOtp,
    required this._ticker,
    Duration resendCooldown = const Duration(seconds: 30),
  }) : _cooldownSeconds = resendCooldown.inSeconds,
       super(OtpVerifyState(resendSecondsLeft: resendCooldown.inSeconds)) {
    on<OtpVerifyStarted>(_onStarted);
    on<OtpCodeChanged>(_onCodeChanged);
    on<OtpSubmitted>(_onSubmitted, transformer: droppable());
    on<OtpCountdownStarted>(_onCountdownStarted, transformer: restartable());
    on<OtpResendRequested>(_onResendRequested, transformer: droppable());
  }

  final GetPendingOtpChallenge _getPendingOtpChallenge;
  final VerifyOtp _verifyOtp;
  final SendOtp _sendOtp;
  final Ticker _ticker;
  final int _cooldownSeconds;

  Future<void> _onStarted(
    OtpVerifyStarted event,
    Emitter<OtpVerifyState> emit,
  ) async {
    final result = await _getPendingOtpChallenge(const NoParams());
    if (result case Ok(:final value?)) {
      emit(
        state.copyWith(
          status: OtpVerifyStatus.ready,
          challenge: value,
          resendSecondsLeft: _cooldownSeconds,
        ),
      );
      if (!isClosed) add(const OtpCountdownStarted());
    } else {
      emit(state.copyWith(status: OtpVerifyStatus.missingChallenge));
    }
  }

  void _onCodeChanged(OtpCodeChanged event, Emitter<OtpVerifyState> emit) {
    final digits = event.code.replaceAll(RegExp(r'\D'), '');
    final code = digits.length > OtpVerifyState.codeLength
        ? digits.substring(0, OtpVerifyState.codeLength)
        : digits;
    final isFailed = state.status == OtpVerifyStatus.failure;
    emit(
      state.copyWith(
        code: code,
        status: isFailed ? OtpVerifyStatus.ready : null,
        clearFailure: true,
      ),
    );
    if (state.canSubmit) add(const OtpSubmitted());
  }

  Future<void> _onSubmitted(
    OtpSubmitted event,
    Emitter<OtpVerifyState> emit,
  ) async {
    final challenge = state.challenge;
    if (!state.canSubmit || challenge == null) return;
    emit(state.copyWith(status: OtpVerifyStatus.verifying, clearFailure: true));
    final result = await _verifyOtp(
      VerifyOtpParams(
        verificationId: challenge.verificationId,
        code: state.code,
      ),
    );
    emit(switch (result) {
      Ok() => state.copyWith(status: OtpVerifyStatus.success),
      Err(:final failure) => state.copyWith(
        status: OtpVerifyStatus.failure,
        code: '',
        failure: failure,
      ),
    });
  }

  Future<void> _onCountdownStarted(
    OtpCountdownStarted event,
    Emitter<OtpVerifyState> emit,
  ) {
    return emit.forEach<int>(
      _ticker.countdown(_cooldownSeconds),
      onData: (secondsLeft) => state.copyWith(resendSecondsLeft: secondsLeft),
    );
  }

  Future<void> _onResendRequested(
    OtpResendRequested event,
    Emitter<OtpVerifyState> emit,
  ) async {
    final challenge = state.challenge;
    if (!state.canResend || challenge == null) return;
    emit(state.copyWith(isResending: true, clearFailure: true));
    final result = await _sendOtp(challenge.phoneNumber);
    switch (result) {
      case Ok(:final value):
        emit(
          state.copyWith(
            status: OtpVerifyStatus.ready,
            challenge: value,
            code: '',
            isResending: false,
            resendSecondsLeft: _cooldownSeconds,
          ),
        );
        if (!isClosed) add(const OtpCountdownStarted());
      case Err(:final failure):
        emit(
          state.copyWith(
            status: OtpVerifyStatus.failure,
            isResending: false,
            failure: failure,
          ),
        );
    }
  }
}
