import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/auth/presentation/pages/home_placeholder_page.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';
import '../../auth_fixtures.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

void main() {
  late _MockAuthBloc bloc;
  late _MockProfileBloc profileBloc;

  setUp(() {
    bloc = _MockAuthBloc();
    profileBloc = _MockProfileBloc();
    when(() => profileBloc.state).thenReturn(const UserProfileState());
  });

  Future<void> pump(
    WidgetTester tester,
    AuthState state, {
    UserRole role = UserRole.rider,
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: bloc),
          BlocProvider<UserProfileBloc>.value(value: profileBloc),
        ],
        child: HomePlaceholderPage(role: role),
      ),
    );
  }

  testWidgets('shows the sign-out label when idle', (tester) async {
    await pump(
      tester,
      const AuthState(status: AuthStatus.authenticated, user: testUser),
    );

    expect(find.text('Sign out'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows a spinner on sign out while signing out', (tester) async {
    await pump(
      tester,
      const AuthState(
        status: AuthStatus.authenticated,
        user: testUser,
        isSigningOut: true,
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
  });

  for (final entry in {
    UserRole.rider: 'Signed in as a rider',
    UserRole.driver: 'Signed in as a driver',
  }.entries) {
    testWidgets('shows the ${entry.key.name} role', (tester) async {
      await pump(
        tester,
        const AuthState(status: AuthStatus.authenticated, user: testUser),
        role: entry.key,
      );

      expect(find.text(entry.value), findsOneWidget);
    });
  }

  testWidgets('shows the saved driver profile summary', (tester) async {
    when(() => profileBloc.state).thenReturn(
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: completeDriverProfile,
      ),
    );

    await pump(
      tester,
      const AuthState(status: AuthStatus.authenticated, user: testUser),
      role: UserRole.driver,
    );

    expect(find.text('Imran Khalid'), findsOneWidget);
    expect(find.text('White Toyota Corolla · LEB 4821'), findsOneWidget);
    expect(find.text('Economy driver'), findsOneWidget);
  });

  testWidgets('shows the saved rider email', (tester) async {
    when(() => profileBloc.state).thenReturn(
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: UserProfile(
          uid: 'uid-1',
          role: UserRole.rider,
          name: 'Sara Ahmed',
          email: 'sara@example.com',
        ),
      ),
    );

    await pump(
      tester,
      const AuthState(status: AuthStatus.authenticated, user: testUser),
    );

    expect(find.text('Sara Ahmed'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
  });
}
