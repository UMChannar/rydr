import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';

enum OtpVerifyStatus {
  initial,
  ready,
  verifying,
  success,
  failure,
  missingChallenge,
}

final class OtpVerifyState extends Equatable {
  const OtpVerifyState({
    this.status = OtpVerifyStatus.initial,
    this.challenge,
    this.code = '',
    required this.resendSecondsLeft,
    this.isResending = false,
    this.failure,
  });

  static const codeLength = 6;

  final OtpVerifyStatus status;
  final OtpChallenge? challenge;
  final String code;
  final int resendSecondsLeft;
  final bool isResending;
  final Failure? failure;

  bool get isSubmitting => status == OtpVerifyStatus.verifying;

  bool get canSubmit =>
      challenge != null &&
      code.length == codeLength &&
      !isSubmitting &&
      status != OtpVerifyStatus.success;

  bool get canResend =>
      challenge != null &&
      resendSecondsLeft == 0 &&
      !isResending &&
      status != OtpVerifyStatus.verifying;

  OtpVerifyState copyWith({
    OtpVerifyStatus? status,
    OtpChallenge? challenge,
    String? code,
    int? resendSecondsLeft,
    bool? isResending,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return OtpVerifyState(
      status: status ?? this.status,
      challenge: challenge ?? this.challenge,
      code: code ?? this.code,
      resendSecondsLeft: resendSecondsLeft ?? this.resendSecondsLeft,
      isResending: isResending ?? this.isResending,
      failure: clearFailure ? null : failure ?? this.failure,
    );
  }

  @override
  List<Object?> get props => [
    status,
    challenge,
    code,
    resendSecondsLeft,
    isResending,
    failure,
  ];
}
