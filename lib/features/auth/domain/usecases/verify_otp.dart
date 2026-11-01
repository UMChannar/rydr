import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/auth_user.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp_params.dart';

class VerifyOtp implements UseCase<AuthUser, VerifyOtpParams> {
  const VerifyOtp(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<AuthUser>> call(VerifyOtpParams params) => _repository
      .verifyOtp(verificationId: params.verificationId, code: params.code);
}
