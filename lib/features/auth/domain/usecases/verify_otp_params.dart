import 'package:equatable/equatable.dart';

class VerifyOtpParams extends Equatable {
  const VerifyOtpParams({required this.verificationId, required this.code});

  final String verificationId;
  final String code;

  @override
  List<Object?> get props => [verificationId, code];
}
