import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';

class WatchUserProfile implements StreamUseCase<UserProfile, String> {
  const WatchUserProfile(this._repository);

  final UserProfileRepository _repository;

  @override
  Stream<Result<UserProfile>> call(String params) =>
      _repository.watchProfile(params);
}
