import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

import '../../profile_fixtures.dart';

void main() {
  test('round trips through a map', () {
    final model = UserProfileModel.fromEntity(testProfileDriver);

    final back = UserProfileModel.fromMap(model.toMap());

    expect(back.toEntity(), testProfileDriver);
    expect(model.toMap(), {'uid': 'uid-1', 'role': 'driver'});
  });

  test('a missing role reads as null', () {
    expect(UserProfileModel.fromMap({'uid': 'u'}).role, isNull);
  });

  test('an unknown role reads as null', () {
    expect(
      UserProfileModel.fromMap({'uid': 'u', 'role': 'admin'}).role,
      isNull,
    );
  });

  test('a known role is parsed', () {
    expect(
      UserProfileModel.fromMap({'uid': 'u', 'role': 'rider'}).role,
      UserRole.rider,
    );
  });

  test('a missing uid throws FormatException', () {
    expect(
      () => UserProfileModel.fromMap({'role': 'rider'}),
      throwsFormatException,
    );
  });

  test('a profile without a role serializes a null role', () {
    expect(UserProfileModel.fromEntity(testProfileNoRole).toMap(), {
      'uid': 'uid-1',
      'role': null,
    });
  });
}
