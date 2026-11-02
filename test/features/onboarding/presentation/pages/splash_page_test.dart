import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/onboarding/presentation/pages/splash_page.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../../../helpers/pump_localized.dart';

class _MockUserProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  late _MockUserProfileBloc bloc;
  late _MockAuthBloc authBloc;

  setUpAll(() {
    registerFallbackValue(const UserProfileRetryRequested());
    registerFallbackValue(const AuthSignOutRequested());
  });
  setUp(() {
    bloc = _MockUserProfileBloc();
    authBloc = _MockAuthBloc();
  });

  Future<void> pump(
    WidgetTester tester,
    UserProfileState state, {
    bool dark = false,
    double textScale = 1,
    AuthState authState = const AuthState(),
  }) {
    when(() => bloc.state).thenReturn(state);
    when(() => authBloc.state).thenReturn(authState);
    return tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<UserProfileBloc>.value(value: bloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
        ],
        child: const SplashPage(),
      ),
      dark: dark,
      textScale: textScale,
    );
  }

  testWidgets('shows the logo and tagline while loading', (tester) async {
    await pump(
      tester,
      const UserProfileState(status: UserProfileStatus.loading, uid: 'u'),
    );
    await tester.pumpAndSettle();

    expect(find.text('rydr'), findsOneWidget);
    expect(find.text('Your city, on demand.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a failure shows its message and a retry that re-requests', (
    tester,
  ) async {
    await pump(
      tester,
      const UserProfileState(
        status: UserProfileStatus.failure,
        uid: 'u',
        failure: CacheFailure(),
      ),
    );

    expect(find.text(const CacheFailure().message), findsOneWidget);
    expect(find.text('Your city, on demand.'), findsNothing);

    await tester.tap(find.text('Try again'));

    verify(
      () => bloc.add(any(that: isA<UserProfileRetryRequested>())),
    ).called(1);
  });

  testWidgets('a failure also offers sign out, which signs the user out', (
    tester,
  ) async {
    await pump(
      tester,
      const UserProfileState(
        status: UserProfileStatus.failure,
        uid: 'u',
        failure: CacheFailure(),
      ),
    );

    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Sign out'), findsOneWidget);
    expect(
      tester.getSize(find.byType(TextButton)).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.text('Sign out'));

    verify(
      () => authBloc.add(any(that: isA<AuthSignOutRequested>())),
    ).called(1);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('sign out is disabled while signing out', (tester) async {
    await pump(
      tester,
      const UserProfileState(
        status: UserProfileStatus.failure,
        uid: 'u',
        failure: CacheFailure(),
      ),
      authState: const AuthState(isSigningOut: true),
    );

    final button = tester.widget<TextButton>(find.byType(TextButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('no sign out while loading', (tester) async {
    await pump(tester, const UserProfileState());
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsNothing);
  });

  for (final dark in [false, true]) {
    testWidgets('lays out without overflow at text 1.3, dark=$dark', (
      tester,
    ) async {
      await pump(
        tester,
        const UserProfileState(
          status: UserProfileStatus.failure,
          uid: 'u',
          failure: CacheFailure(),
        ),
        dark: dark,
        textScale: 1.3,
      );
      expect(tester.takeException(), isNull);

      await pump(tester, const UserProfileState(), dark: dark, textScale: 1.3);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
