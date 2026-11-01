import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/auth/presentation/pages/home_placeholder_page.dart';

import '../../../../helpers/pump_localized.dart';
import '../../auth_fixtures.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  late _MockAuthBloc bloc;

  setUp(() => bloc = _MockAuthBloc());

  Future<void> pump(WidgetTester tester, AuthState state) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpLocalized(
      BlocProvider<AuthBloc>.value(
        value: bloc,
        child: const HomePlaceholderPage(),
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
}
