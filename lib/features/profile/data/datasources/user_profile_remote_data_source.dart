import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

abstract interface class UserProfileRemoteDataSource {
  /// The stored profile on listen (null when none exists), then every change.
  Stream<UserProfileModel?> watchProfile(String uid);

  /// Throws a `ServerException` when the user already has a role.
  Future<void> setRole(String uid, UserRole role);

  /// Stores the profile details and keeps the stored role. Throws a
  /// `ServerException` when no role is stored yet or [profile] has another
  /// one. A non-null [newPhotoPath] replaces the stored photo.
  Future<void> saveProfile(UserProfileModel profile, {String? newPhotoPath});
}
