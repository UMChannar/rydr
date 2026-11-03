import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/router/app_guards.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';

import '../../features/auth/auth_fixtures.dart';
import '../../features/profile/profile_fixtures.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockPreferences extends Mock implements PreferencesService {}

/// How far the user is: what the auth and profile blocs currently hold.
enum _Who {
  authUnknown,
  signedOut,
  loadingProfile,
  needsRole,
  needsProfile,
  rider,
  driver,
}

void main() {
  late _MockAuthBloc authBloc;
  late _MockProfileBloc profileBloc;
  late _MockPreferences prefs;
  late List<RouteGuard> guards;

  setUp(() {
    authBloc = _MockAuthBloc();
    profileBloc = _MockProfileBloc();
    prefs = _MockPreferences();
    guards = appGuards(
      authBloc: authBloc,
      profileBloc: profileBloc,
      prefs: prefs,
    );
  });

  UserProfileState loaded(UserProfile profile) => UserProfileState(
    status: UserProfileStatus.success,
    uid: testUser.uid,
    profile: profile,
  );

  void arrange({required bool seen, required _Who who}) {
    when(() => prefs.onboardingSeen).thenReturn(seen);
    const signedIn = AuthState(
      status: AuthStatus.authenticated,
      user: testUser,
    );
    final (auth, profile) = switch (who) {
      _Who.authUnknown => (const AuthState(), const UserProfileState()),
      _Who.signedOut => (
        const AuthState(status: AuthStatus.unauthenticated),
        const UserProfileState(),
      ),
      _Who.loadingProfile => (
        signedIn,
        const UserProfileState(
          status: UserProfileStatus.loading,
          uid: 'uid-1',
        ),
      ),
      _Who.needsRole => (signedIn, loaded(const UserProfile(uid: 'uid-1'))),
      _Who.needsProfile => (signedIn, loaded(testProfileRider)),
      _Who.rider => (signedIn, loaded(completeRiderProfile)),
      _Who.driver => (signedIn, loaded(completeDriverProfile)),
    };
    when(() => authBloc.state).thenReturn(auth);
    when(() => profileBloc.state).thenReturn(profile);
  }

  /// Follows redirects the way the router does and returns the path taken.
  List<String> hops(String from) {
    final path = [from];
    for (var i = 0; i < 6; i++) {
      final next = resolveRedirect(path.last, guards);
      if (next == null) return path;
      path.add(next);
    }
    fail('Redirect loop from $from: $path');
  }

  const splash = Routes.splash;
  const onboarding = Routes.onboarding;
  const phone = Routes.phoneEntry;
  const otp = Routes.otpVerify;
  const role = Routes.roleSelect;
  const profile = Routes.profileSetup;
  const rider = Routes.riderHome;
  const driver = Routes.driverHome;
  const preview = Routes.themePreview;

  // seen, who, location -> where the user ends up.
  final landing = <(bool, _Who, String), String>{
    for (final location in [
      splash,
      phone,
      role,
      profile,
      rider,
      driver,
      preview,
    ])
      for (final who in _Who.values) (false, who, location): onboarding,
    for (final who in _Who.values) (false, who, onboarding): onboarding,
    (true, _Who.authUnknown, onboarding): splash,
    (true, _Who.signedOut, onboarding): phone,
    (true, _Who.loadingProfile, onboarding): splash,
    (true, _Who.needsRole, onboarding): role,
    (true, _Who.needsProfile, onboarding): profile,
    (true, _Who.rider, onboarding): rider,
    (true, _Who.driver, onboarding): driver,
    (true, _Who.authUnknown, splash): splash,
    for (final location in [phone, otp, role, profile, rider, driver, preview])
      (true, _Who.authUnknown, location): splash,
    (true, _Who.signedOut, phone): phone,
    (true, _Who.signedOut, otp): otp,
    for (final location in [splash, role, profile, rider, driver, preview])
      (true, _Who.signedOut, location): phone,
    (true, _Who.loadingProfile, splash): splash,
    for (final location in [phone, otp, role, profile, rider, driver])
      (true, _Who.loadingProfile, location): splash,
    for (final location in [splash, phone, otp, profile, rider, driver])
      (true, _Who.needsRole, location): role,
    (true, _Who.needsRole, role): role,
    for (final location in [splash, phone, otp, role, rider, driver])
      (true, _Who.needsProfile, location): profile,
    (true, _Who.needsProfile, profile): profile,
    for (final location in [splash, phone, otp, role, profile, driver])
      (true, _Who.rider, location): rider,
    (true, _Who.rider, rider): rider,
    for (final location in [splash, phone, otp, role, profile, rider])
      (true, _Who.driver, location): driver,
    (true, _Who.driver, driver): driver,
    for (final who in [
      _Who.loadingProfile,
      _Who.needsRole,
      _Who.needsProfile,
      _Who.rider,
      _Who.driver,
    ])
      (true, who, preview): preview,
  };

  for (final entry in landing.entries) {
    final (seen, who, location) = entry.key;
    test('seen=$seen $who at $location -> ${entry.value}', () {
      arrange(seen: seen, who: who);

      final path = hops(location);

      expect(path.last, entry.value);
      expect(path.length - 1, lessThanOrEqualTo(2), reason: '$path');
    });
  }

  group('rider place routes', () {
    final search = Routes.riderSearch('dropoff');
    final pick = Routes.riderPickOnMap('home');

    test('a rider stays on them', () {
      arrange(seen: true, who: _Who.rider);

      expect(hops(search), [search]);
      expect(hops(pick), [pick]);
    });

    test('a driver is sent to the driver home', () {
      arrange(seen: true, who: _Who.driver);

      expect(hops(search).last, driver);
      expect(hops(pick).last, driver);
    });

    test('a signed-out user is sent to the phone screen', () {
      arrange(seen: true, who: _Who.signedOut);

      expect(hops(search).last, phone);
    });

    test('a rider still loading is parked on the splash', () {
      arrange(seen: true, who: _Who.loadingProfile);

      expect(hops(search).last, splash);
    });
  });

  test('the first guard that redirects wins: onboarding before auth', () {
    arrange(seen: false, who: _Who.signedOut);

    expect(resolveRedirect(phone, guards), onboarding);
  });

  test(
    'the first hop for a signed-in user on an auth screen is the splash',
    () {
      arrange(seen: true, who: _Who.rider);

      expect(resolveRedirect(phone, guards), splash);
    },
  );

  test('guards read live state on every call', () {
    arrange(seen: true, who: _Who.loadingProfile);
    expect(hops(rider), [rider, splash]);

    arrange(seen: true, who: _Who.rider);
    expect(hops(splash), [splash, rider]);
  });
}
