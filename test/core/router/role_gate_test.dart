import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/router/role_gate.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

void main() {
  UserProfileState loaded(String uid, UserRole? role) => UserProfileState(
    status: UserProfileStatus.success,
    uid: uid,
    profile: UserProfile(uid: uid, role: role),
  );

  RoleGate resolve({
    AuthStatus status = AuthStatus.authenticated,
    String? uid = 'uid-1',
    required UserProfileState profile,
  }) => resolveRoleGate(authStatus: status, authUid: uid, profile: profile);

  group('signed out', () {
    for (final status in [AuthStatus.unknown, AuthStatus.unauthenticated]) {
      test('$status', () {
        expect(
          resolve(status: status, uid: null, profile: loaded('uid-1', null)),
          RoleGate.signedOut,
        );
      });
    }

    test('authenticated without a uid', () {
      expect(
        resolve(uid: null, profile: loaded('uid-1', UserRole.rider)),
        RoleGate.signedOut,
      );
    });
  });

  group('unknown', () {
    test('profile not started', () {
      expect(resolve(profile: const UserProfileState()), RoleGate.unknown);
    });

    test('profile loading', () {
      expect(
        resolve(
          profile: const UserProfileState(
            status: UserProfileStatus.loading,
            uid: 'uid-1',
          ),
        ),
        RoleGate.unknown,
      );
    });

    test('profile failed', () {
      expect(
        resolve(
          profile: const UserProfileState(
            status: UserProfileStatus.failure,
            uid: 'uid-1',
            failure: CacheFailure(),
          ),
        ),
        RoleGate.unknown,
      );
    });

    test('profile belongs to another uid', () {
      expect(
        resolve(profile: loaded('uid-2', UserRole.driver)),
        RoleGate.unknown,
      );
    });
  });

  group('resolved', () {
    test('no role yet', () {
      expect(resolve(profile: loaded('uid-1', null)), RoleGate.needsRole);
    });

    test('rider', () {
      expect(
        resolve(profile: loaded('uid-1', UserRole.rider)),
        RoleGate.rider,
      );
    });

    test('driver', () {
      expect(
        resolve(profile: loaded('uid-1', UserRole.driver)),
        RoleGate.driver,
      );
    });
  });
}
