import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/onboarding/presentation/pages/role_select_page.dart';
import 'package:rydr/features/onboarding/presentation/widgets/role_option_card.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role_params.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../../../helpers/pump_localized.dart';

class _MockUserProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockSetUserRole extends Mock implements SetUserRole {}

void main() {
  late _MockUserProfileBloc profileBloc;
  late _MockSetUserRole setUserRole;

  setUp(() async {
    profileBloc = _MockUserProfileBloc();
    when(() => profileBloc.state).thenReturn(
      const UserProfileState(status: UserProfileStatus.success, uid: 'uid-1'),
    );
    setUserRole = _MockSetUserRole();
    registerFallbackValue(
      const SetUserRoleParams(uid: 'uid-1', role: UserRole.rider),
    );
    await sl.reset();
    sl.registerFactory(() => RoleSelectCubit(setUserRole: setUserRole));
  });

  tearDown(() => sl.reset());

  SemanticsNode semanticsOf(WidgetTester tester, String title) {
    final card = find.ancestor(
      of: find.text(title),
      matching: find.byType(RoleOptionCard),
    );
    return tester.getSemantics(
      find.descendant(of: card, matching: find.byType(Semantics)).first,
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    BlocProvider<UserProfileBloc>.value(
      value: profileBloc,
      child: const RoleSelectPage(),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('shows both roles with rider preselected', (tester) async {
    await pump(tester);

    expect(find.text('How will you use Rydr?'), findsOneWidget);
    expect(find.text('I need rides'), findsOneWidget);
    expect(find.text('I want to drive'), findsOneWidget);
    expect(find.text('Continue as rider'), findsOneWidget);
    expect(find.bySemanticsLabel('Step 2 of 3'), findsOneWidget);
  });

  testWidgets('tapping driver changes the CTA and the checked state', (
    tester,
  ) async {
    await pump(tester);
    expect(
      semanticsOf(tester, 'I need rides'),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );

    await tester.tap(find.text('I want to drive'));
    await tester.pumpAndSettle();

    expect(find.text('Continue as driver'), findsOneWidget);
    expect(
      semanticsOf(tester, 'I want to drive'),
      isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true),
    );
    expect(
      semanticsOf(tester, 'I need rides'),
      isSemantics(isChecked: false, isInMutuallyExclusiveGroup: true),
    );
  });

  testWidgets('submitting sends the chosen role for the signed-in user', (
    tester,
  ) async {
    when(() => setUserRole(any())).thenAnswer((_) async => const Ok(null));
    await pump(tester);

    await tester.tap(find.text('I want to drive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as driver'));
    await tester.pump();

    verify(
      () => setUserRole(
        const SetUserRoleParams(uid: 'uid-1', role: UserRole.driver),
      ),
    ).called(1);
  });

  testWidgets('the button stays loading while submitting and after success', (
    tester,
  ) async {
    final gate = Completer<Result<void>>();
    when(() => setUserRole(any())).thenAnswer((_) => gate.future);
    await pump(tester);

    await tester.tap(find.text('Continue as rider'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    gate.complete(const Ok(null));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Continue as rider'), findsNothing);
  });

  testWidgets('a failure shows a snackbar and re-enables the button', (
    tester,
  ) async {
    when(
      () => setUserRole(any()),
    ).thenAnswer((_) async => const Err(ServerFailure()));
    await pump(tester);

    await tester.tap(find.text('Continue as rider'));
    await tester.pump();
    await tester.pump();

    expect(find.text(const ServerFailure().message), findsOneWidget);
    expect(find.text('Continue as rider'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('lays out without overflow at 360dp, text 1.3, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
    });
  }
}
