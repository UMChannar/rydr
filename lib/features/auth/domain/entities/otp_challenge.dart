import 'package:equatable/equatable.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';

class OtpChallenge extends Equatable {
  const OtpChallenge({
    required this.verificationId,
    required this.phoneNumber,
    this.demoCode,
  });

  final String verificationId;
  final PhoneNumber phoneNumber;

  /// Only set by the simulated backend, so the demo can show the code.
  final String? demoCode;

  @override
  List<Object?> get props => [verificationId, phoneNumber, demoCode];
}
