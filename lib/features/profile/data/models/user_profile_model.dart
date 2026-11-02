import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

class UserProfileModel {
  const UserProfileModel({required this.uid, this.role});

  factory UserProfileModel.fromEntity(UserProfile profile) =>
      UserProfileModel(uid: profile.uid, role: profile.role);

  /// An unknown or missing role reads as null. Throws [FormatException] when
  /// the uid is missing.
  factory UserProfileModel.fromMap(Map<String, dynamic> map) {
    final uid = map['uid'];
    if (uid is! String) throw const FormatException('Malformed user profile');
    return UserProfileModel(
      uid: uid,
      role: UserRole.values.asNameMap()[map['role']],
    );
  }

  final String uid;
  final UserRole? role;

  UserProfile toEntity() => UserProfile(uid: uid, role: role);

  Map<String, dynamic> toMap() => {'uid': uid, 'role': role?.name};
}
