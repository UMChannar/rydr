import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../profile_fixtures.dart';

void main() {
  group('isComplete', () {
    final cases = <(String, UserProfile, bool)>[
      ('no role', const UserProfile(uid: 'u', name: 'Sara'), false),
      ('rider without name', testProfileRider, false),
      (
        'rider with blank name',
        const UserProfile(uid: 'u', role: UserRole.rider, name: '  '),
        false,
      ),
      ('rider with name', completeRiderProfile, true),
      (
        'driver without details',
        const UserProfile(uid: 'u', role: UserRole.driver, name: 'Imran'),
        false,
      ),
      (
        'driver with details but no name',
        const UserProfile(
          uid: 'u',
          role: UserRole.driver,
          driverDetails: testDriverDetails,
        ),
        false,
      ),
      ('driver with name and details', completeDriverProfile, true),
    ];
    for (final (label, profile, expected) in cases) {
      test(label, () => expect(profile.isComplete, expected));
    }
  });

  test('copyWith replaces only the given fields', () {
    final updated = completeRiderProfile.copyWith(email: 'a@b.co');

    expect(updated.email, 'a@b.co');
    expect(updated.name, 'Sara Ahmed');
    expect(updated.uid, 'uid-1');
  });
}
