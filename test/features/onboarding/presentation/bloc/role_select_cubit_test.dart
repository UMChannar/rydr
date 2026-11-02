import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_state.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';

class _MockSetUserRole extends Mock implements SetUserRole {}

void main() {
  const riderParams = SetUserRoleParams(uid: 'uid-1', role: UserRole.rider);
  const driverParams = SetUserRoleParams(uid: 'uid-1', role: UserRole.driver);

  late _MockSetUserRole setUserRole;

  setUp(() {
    setUserRole = _MockSetUserRole();
    registerFallbackValue(riderParams);
  });

  RoleSelectCubit build() => RoleSelectCubit(setUserRole: setUserRole);

  test('rider is preselected', () {
    expect(build().state.selected, UserRole.rider);
  });

  blocTest<RoleSelectCubit, RoleSelectState>(
    'selecting driver changes the selection',
    build: build,
    act: (c) => c.roleSelected(UserRole.driver),
    expect: () => [const RoleSelectState(selected: UserRole.driver)],
  );

  blocTest<RoleSelectCubit, RoleSelectState>(
    'submitting the default role succeeds',
    setUp: () => when(
      () => setUserRole(riderParams),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (c) => c.submitted(uid: 'uid-1'),
    expect: () => [
      const RoleSelectState(status: RoleSelectStatus.submitting),
      const RoleSelectState(status: RoleSelectStatus.success),
    ],
  );

  blocTest<RoleSelectCubit, RoleSelectState>(
    'submitting the chosen role passes it on',
    setUp: () => when(
      () => setUserRole(driverParams),
    ).thenAnswer((_) async => const Ok(null)),
    build: build,
    act: (c) => c
      ..roleSelected(UserRole.driver)
      ..submitted(uid: 'uid-1'),
    verify: (_) => verify(() => setUserRole(driverParams)).called(1),
  );

  blocTest<RoleSelectCubit, RoleSelectState>(
    'a failure keeps the selection and allows another try',
    setUp: () {
      var calls = 0;
      when(() => setUserRole(any())).thenAnswer(
        (_) async => calls++ == 0 ? const Err(ServerFailure()) : const Ok(null),
      );
    },
    build: build,
    act: (c) async {
      c.roleSelected(UserRole.driver);
      await c.submitted(uid: 'uid-1');
      await c.submitted(uid: 'uid-1');
    },
    expect: () => [
      const RoleSelectState(selected: UserRole.driver),
      const RoleSelectState(
        selected: UserRole.driver,
        status: RoleSelectStatus.submitting,
      ),
      const RoleSelectState(
        selected: UserRole.driver,
        status: RoleSelectStatus.failure,
        failure: ServerFailure(),
      ),
      const RoleSelectState(
        selected: UserRole.driver,
        status: RoleSelectStatus.submitting,
      ),
      const RoleSelectState(
        selected: UserRole.driver,
        status: RoleSelectStatus.success,
      ),
    ],
  );

  test('a double submit calls the use case once', () async {
    final gate = Completer<Result<void>>();
    when(() => setUserRole(any())).thenAnswer((_) => gate.future);
    final cubit = build();

    final first = cubit.submitted(uid: 'uid-1');
    final second = cubit.submitted(uid: 'uid-1');
    gate.complete(const Ok(null));
    await Future.wait([first, second]);

    verify(() => setUserRole(any())).called(1);
  });

  test('selection is ignored while submitting and after success', () async {
    final gate = Completer<Result<void>>();
    when(() => setUserRole(any())).thenAnswer((_) => gate.future);
    final cubit = build();

    final pending = cubit.submitted(uid: 'uid-1');
    cubit.roleSelected(UserRole.driver);
    expect(cubit.state.selected, UserRole.rider);

    gate.complete(const Ok(null));
    await pending;
    cubit.roleSelected(UserRole.driver);

    expect(cubit.state.selected, UserRole.rider);
    expect(cubit.state.status, RoleSelectStatus.success);
  });
}
