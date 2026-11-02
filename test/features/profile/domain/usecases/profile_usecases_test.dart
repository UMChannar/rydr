import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';
import 'package:rydr/features/profile/domain/usecases/watch_user_profile.dart';

import '../../profile_fixtures.dart';

class _MockRepository extends Mock implements UserProfileRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('WatchUserProfile delegates with the uid', () async {
    when(
      () => repository.watchProfile('uid-1'),
    ).thenAnswer((_) => Stream.value(const Ok(testProfileRider)));

    final results = await WatchUserProfile(repository)('uid-1').toList();

    expect((results.single as Ok).value, testProfileRider);
  });

  test('SetUserRole delegates and passes Ok through', () async {
    when(
      () => repository.setRole(uid: 'uid-1', role: UserRole.driver),
    ).thenAnswer((_) async => const Ok(null));

    final result = await SetUserRole(repository)(
      const SetUserRoleParams(uid: 'uid-1', role: UserRole.driver),
    );

    expect(result, isA<Ok<void>>());
  });

  test('SetUserRole passes Err through', () async {
    when(
      () => repository.setRole(uid: 'uid-1', role: UserRole.rider),
    ).thenAnswer((_) async => const Err(ServerFailure()));

    final result = await SetUserRole(repository)(
      const SetUserRoleParams(uid: 'uid-1', role: UserRole.rider),
    );

    expect((result as Err).failure, const ServerFailure());
  });

  test('SetUserRoleParams compares by value', () {
    expect(
      const SetUserRoleParams(uid: 'a', role: UserRole.rider),
      const SetUserRoleParams(uid: 'a', role: UserRole.rider),
    );
  });
}
