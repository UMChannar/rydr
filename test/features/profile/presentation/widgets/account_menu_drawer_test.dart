import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_drawer.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_entry.dart';

import '../../../../helpers/pump_localized.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

void main() {
  late _MockAuthBloc auth;
  late _MockProfileBloc profile;

  setUp(() {
    auth = _MockAuthBloc();
    profile = _MockProfileBloc();
    when(() => auth.state).thenReturn(const AuthState());
    when(() => profile.state).thenReturn(const UserProfileState());
  });

  Future<GlobalKey<ScaffoldState>> pumpDrawer(
    WidgetTester tester, {
    required List<Widget> entries,
  }) async {
    final key = GlobalKey<ScaffoldState>();
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<UserProfileBloc>.value(value: profile),
        ],
        child: Scaffold(
          key: key,
          drawer: AccountMenuDrawer(entries: entries),
          body: const SizedBox.expand(),
        ),
      ),
    );
    key.currentState!.openDrawer();
    await tester.pumpAndSettle();
    return key;
  }

  testWidgets('shows the entries and tapping one closes the drawer first', (
    tester,
  ) async {
    var taps = 0;
    await pumpDrawer(
      tester,
      entries: [
        AccountMenuEntry(
          icon: Icons.payments_outlined,
          label: 'Earnings',
          onTap: () => taps++,
        ),
        AccountMenuEntry(
          icon: Icons.history,
          label: 'Trip history',
          onTap: () {},
        ),
      ],
    );

    expect(find.text('Earnings'), findsOneWidget);
    expect(find.text('Trip history'), findsOneWidget);
    expect(
      tester.getSize(find.byType(ListTile).first).height,
      greaterThanOrEqualTo(AppSizes.tapTarget),
    );

    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(find.byType(AccountMenuDrawer), findsNothing);
  });

  testWidgets('shows no entries by default', (tester) async {
    await pumpDrawer(tester, entries: const []);

    expect(find.byType(AccountMenuEntry), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);
  });

  testWidgets('an entry works with no Scaffold above it', (tester) async {
    var taps = 0;
    await tester.pumpLocalized(
      Material(
        child: AccountMenuEntry(
          icon: Icons.history,
          label: 'Trip history',
          onTap: () => taps++,
        ),
      ),
    );

    await tester.tap(find.text('Trip history'));

    expect(taps, 1);
  });
}
