import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/auth/domain/entities/otp_challenge.dart';
import 'package:rydr/features/auth/domain/repositories/auth_repository.dart';

class GetPendingOtpChallenge implements UseCase<OtpChallenge?, NoParams> {
  const GetPendingOtpChallenge(this._repository);

  final AuthRepository _repository;

  @override
  Future<Result<OtpChallenge?>> call(NoParams params) =>
      _repository.getPendingChallenge();
}
