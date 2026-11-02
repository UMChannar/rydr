import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

class UserProfile extends Equatable {
  const UserProfile({required this.uid, this.role});

  final String uid;

  /// Null until the user has picked a role.
  final UserRole? role;

  UserProfile copyWith({UserRole? role}) =>
      UserProfile(uid: uid, role: role ?? this.role);

  @override
  List<Object?> get props => [uid, role];
}
