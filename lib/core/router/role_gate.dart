import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

/// What the role guard needs to know about the user.
enum RoleGate { signedOut, unknown, needsRole, needsProfile, rider, driver }

/// [RoleGate.unknown] until the profile loaded for the current auth user, so a
/// stale or loading profile never routes the user. [RoleGate.needsProfile] is
/// a role without the details that role needs.
RoleGate resolveRoleGate({
  required AuthStatus authStatus,
  required String? authUid,
  required UserProfileState profile,
}) {
  if (authStatus != AuthStatus.authenticated || authUid == null) {
    return RoleGate.signedOut;
  }
  if (profile.uid != authUid || profile.status != UserProfileStatus.success) {
    return RoleGate.unknown;
  }
  final loaded = profile.profile;
  return switch (loaded?.role) {
    null => RoleGate.needsRole,
    _ when !loaded!.isComplete => RoleGate.needsProfile,
    UserRole.rider => RoleGate.rider,
    UserRole.driver => RoleGate.driver,
  };
}
