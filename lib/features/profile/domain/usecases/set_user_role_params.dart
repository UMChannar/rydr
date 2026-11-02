import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

class SetUserRoleParams extends Equatable {
  const SetUserRoleParams({required this.uid, required this.role});

  final String uid;
  final UserRole role;

  @override
  List<Object?> get props => [uid, role];
}
