sealed class OtpVerifyEvent {
  const OtpVerifyEvent();
}

final class OtpVerifyStarted extends OtpVerifyEvent {
  const OtpVerifyStarted();
}

final class OtpCodeChanged extends OtpVerifyEvent {
  const OtpCodeChanged(this.code);

  final String code;
}

final class OtpSubmitted extends OtpVerifyEvent {
  const OtpSubmitted();
}

final class OtpCountdownStarted extends OtpVerifyEvent {
  const OtpCountdownStarted();
}

final class OtpResendRequested extends OtpVerifyEvent {
  const OtpResendRequested();
}
