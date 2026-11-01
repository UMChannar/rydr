import 'package:rydr/features/auth/data/models/auth_user_model.dart';
import 'package:rydr/features/auth/data/models/otp_challenge_model.dart';

abstract interface class AuthRemoteDataSource {
  /// Current user on listen, then every change.
  Stream<AuthUserModel?> authStateChanges();

  Future<OtpChallengeModel> sendOtp(String e164PhoneNumber);

  Future<AuthUserModel> verifyOtp({
    required String verificationId,
    required String code,
  });

  Future<void> signOut();
}
