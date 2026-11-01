import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/data/models/auth_user_model.dart';

import '../../auth_fixtures.dart';

void main() {
  test('round-trips through a map', () {
    final model = AuthUserModel.fromEntity(testUser);

    expect(model.toMap(), {'uid': 'uid-1', 'phone_number': '+923001234567'});
    expect(AuthUserModel.fromMap(model.toMap()).toEntity(), testUser);
  });

  test('fromMap rejects missing fields', () {
    expect(
      () => AuthUserModel.fromMap({'uid': 'x'}),
      throwsA(isA<FormatException>()),
    );
  });
}
