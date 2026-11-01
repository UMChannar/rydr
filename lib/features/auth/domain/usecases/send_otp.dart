import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/entities/phone_number.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';

class SendOtp implements UseCase<OtpChallenge, PhoneNumber> {
  const SendOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<OtpChallenge>> call(PhoneNumber params) =>
      _repository.sendOtp(params);
}
