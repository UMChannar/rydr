import 'package:rydr/core/error/failures.dart';

/// Codes copy Firebase's strings so a Firebase datasource can pass
/// `FirebaseAuthException.code` straight through.
abstract final class AuthErrorCodes {
  static const invalidPhoneNumber = 'invalid-phone-number';
  static const invalidCode = 'invalid-verification-code';
  static const sessionExpired = 'session-expired';
  static const tooManyRequests = 'too-many-requests';
}

Failure authFailureForCode(String? code) => switch (code) {
  AuthErrorCodes.invalidPhoneNumber => const AuthFailure(
    "That phone number doesn't look right.",
  ),
  AuthErrorCodes.invalidCode => const AuthFailure(
    "That code isn't right. Check it and try again.",
  ),
  AuthErrorCodes.sessionExpired => const AuthFailure(
    'That code has expired. Request a new one.',
  ),
  AuthErrorCodes.tooManyRequests => const AuthFailure(
    'Too many attempts. Please wait a moment and request a new code.',
  ),
  _ => const AuthFailure(),
};
