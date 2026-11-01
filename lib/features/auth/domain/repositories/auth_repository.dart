import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';

abstract interface class AuthRepository {
  /// Emits the current user (or null) on listen, then every change.
  Stream<Result<AuthUser?>> watchAuthState();

  Future<Result<OtpChallenge>> sendOtp(PhoneNumber phoneNumber);

  /// The challenge from the last successful [sendOtp], if any.
  Future<Result<OtpChallenge?>> getPendingChallenge();

  Future<Result<AuthUser>> verifyOtp({
    required String verificationId,
    required String code,
  });

  Future<Result<void>> signOut();
}
