import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  const UserProfileRepositoryImpl({
    required this._remote,
    required this._logger,
  });

  final UserProfileRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Stream<Result<UserProfile>> watchProfile(String uid) => guardStream(
    () => _remote
        .watchProfile(uid)
        .map((model) => model?.toEntity() ?? UserProfile(uid: uid)),
    logger: _logger,
  );

  @override
  Future<Result<void>> setRole({required String uid, required UserRole role}) =>
      guard(() => _remote.setRole(uid, role), logger: _logger);

  @override
  Future<Result<void>> saveProfile(
    UserProfile profile, {
    String? newPhotoPath,
  }) => guard(
    () => _remote.saveProfile(
      UserProfileModel.fromEntity(profile),
      newPhotoPath: newPhotoPath,
    ),
    logger: _logger,
  );
}
