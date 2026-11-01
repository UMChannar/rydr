import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';

class OtpChallengeModel {
  const OtpChallengeModel({required this.verificationId, this.demoCode});

  final String verificationId;
  final String? demoCode;

  OtpChallenge toEntity(PhoneNumber phoneNumber) => OtpChallenge(
    verificationId: verificationId,
    phoneNumber: phoneNumber,
    demoCode: demoCode,
  );
}
