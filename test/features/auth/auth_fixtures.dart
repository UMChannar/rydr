import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';

const testPhone = PhoneNumber(
  country: Countries.pakistan,
  nationalNumber: '3001234567',
);

const testChallenge = OtpChallenge(
  verificationId: 'vid-1',
  phoneNumber: testPhone,
  demoCode: '123456',
);

const testUser = AuthUser(uid: 'uid-1', phoneNumber: '+923001234567');
