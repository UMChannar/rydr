import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';

class SetUserRole implements UseCase<void, SetUserRoleParams> {
  const SetUserRole(this._repository);

  final UserProfileRepository _repository;

  @override
  Future<Result<void>> call(SetUserRoleParams params) =>
      _repository.setRole(uid: params.uid, role: params.role);
}
