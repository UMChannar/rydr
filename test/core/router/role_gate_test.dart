import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/router/role_gate.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../features/profile/profile_fixtures.dart';

void main() {
  // A role with a name (and vehicle for drivers) counts as a finished profile.
  UserProfile profileFor(String uid, UserRole? role) => switch (role) {
    UserRole.rider => UserProfile(uid: uid, role: role, name: 'Sara Ahmed'),
    UserRole.driver => UserProfile(
      uid: uid,
      role: role,
      name: 'Imran Khalid',
      driverDetails: testDriverDetails,
    ),
    null => UserProfile(uid: uid),
  };

  UserProfileState loaded(String uid, UserRole? role) => UserProfileState(
    status: UserProfileStatus.success,
    uid: uid,
    profile: profileFor(uid, role),
  );

  UserProfileState loadedProfile(UserProfile profile) => UserProfileState(
    status: UserProfileStatus.success,
    uid: profile.uid,
    profile: profile,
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

  group('needs profile', () {
    final cases = <String, UserProfile>{
      'rider without a name': testProfileRider,
      'driver without a name or vehicle': testProfileDriver,
      'driver with a name but no vehicle': const UserProfile(
        uid: 'uid-1',
        role: UserRole.driver,
        name: 'Imran Khalid',
      ),
    };
    cases.forEach((label, profile) {
      test(label, () {
        expect(
          resolve(profile: loadedProfile(profile)),
          RoleGate.needsProfile,
        );
      });
    });

    test('a complete rider and driver are resolved', () {
      expect(
        resolve(profile: loadedProfile(completeRiderProfile)),
        RoleGate.rider,
      );
      expect(
        resolve(profile: loadedProfile(completeDriverProfile)),
        RoleGate.driver,
      );
    });
  });
}
