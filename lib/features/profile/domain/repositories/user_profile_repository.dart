import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

abstract interface class UserProfileRepository {
  /// Emits the profile on listen (a profile without a role when none exists
  /// yet), then every change.
  Stream<Result<UserProfile>> watchProfile(String uid);

  /// The role can only be set once per user.
  Future<Result<void>> setRole({required String uid, required UserRole role});

  /// Stores the profile details. The stored role is never changed. When
  /// [newPhotoPath] is set the file becomes the profile photo.
  Future<Result<void>> saveProfile(
    UserProfile profile, {
    String? newPhotoPath,
  });
}
