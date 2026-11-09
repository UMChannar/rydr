import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/app_guards.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/domain/services/phone_number_validator.dart';
import 'package:rydr/features/auth/domain/usecases/get_pending_otp_challenge.dart';
import 'package:rydr/features/auth/domain/usecases/send_otp.dart';
import 'package:rydr/features/auth/domain/usecases/verify_otp.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';
import 'package:rydr/features/auth/presentation/pages/otp_verify_page.dart';
import 'package:rydr/features/auth/presentation/pages/phone_entry_page.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/onboarding/presentation/pages/role_select_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/splash_page.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/services/profile_validator.dart';
import 'package:rydr/features/profile/domain/usecases/pick_profile_photo.dart';
import 'package:rydr/features/profile/domain/usecases/save_user_profile.dart';
import 'package:rydr/features/profile/domain/usecases/set_user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';
import 'package:rydr/features/rider_home/presentation/pages/rider_home_page.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/l10n/app_localizations.dart';

import '../../features/auth/auth_fixtures.dart';
import '../../features/booking/booking_fixtures.dart';
import '../../features/profile/profile_fixtures.dart';
import '../../helpers/fake_clock.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockLocationBloc extends MockBloc<LocationEvent, LocationState>
    implements LocationBloc {}

class _MockNearbyBloc extends MockBloc<NearbyDriversEvent, NearbyDriversState>
    implements NearbyDriversBloc {}

class _MockBookingBloc extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

class _MockShortcutsBloc
    extends MockBloc<PlaceShortcutsEvent, PlaceShortcutsState>
    implements PlaceShortcutsBloc {}

class _MockPreferences extends Mock implements PreferencesService {}

class _MockSetUserRole extends Mock implements SetUserRole {}

class _MockSaveProfile extends Mock implements SaveUserProfile {}

class _MockPickPhoto extends Mock implements PickProfilePhoto {}

class _MockSendOtp extends Mock implements SendOtp {}

class _MockVerifyOtp extends Mock implements VerifyOtp {}

class _MockGetPending extends Mock implements GetPendingOtpChallenge {}

class _SilentTicker extends Ticker {
  const _SilentTicker();

  @override
  Stream<int> countdown(
    int from, {
    Duration interval = const Duration(seconds: 1),
  }) => const Stream<int>.empty();
}

void main() {
  const unknown = AuthState();
  const unauthenticated = AuthState(status: AuthStatus.unauthenticated);
  const authenticated = AuthState(
    status: AuthStatus.authenticated,
    user: testUser,
  );

  const profileLoading = UserProfileState(
    status: UserProfileStatus.loading,
    uid: 'uid-1',
  );
  const needsRole = UserProfileState(
    status: UserProfileStatus.success,
    uid: 'uid-1',
    profile: UserProfile(uid: 'uid-1'),
  );
  const riderProfile = UserProfileState(
    status: UserProfileStatus.success,
    uid: 'uid-1',
    profile: UserProfile(uid: 'uid-1', role: UserRole.rider),
  );
  const riderComplete = UserProfileState(
    status: UserProfileStatus.success,
    uid: 'uid-1',
    profile: completeRiderProfile,
  );

  late _MockAuthBloc authBloc;
  late _MockProfileBloc profileBloc;
  late StreamController<AuthState> states;
  late StreamController<UserProfileState> profileStates;
  late AuthState current;
  late UserProfileState currentProfile;
  late Listenable refresh;
  late GoRouter router;

  setUp(() async {
    final getPending = _MockGetPending();
    when(
      () => getPending(const NoParams()),
    ).thenAnswer((_) async => const Ok(testChallenge));
    await sl.reset();
    final locationBloc = _MockLocationBloc();
    // A failed location check renders a static screen, so the page settles
    // without the map, its tiles or any animation.
    when(() => locationBloc.state).thenReturn(
      const LocationState(
        status: LocationStatus.failure,
        failure: UnexpectedFailure(),
      ),
    );
    final nearbyBloc = _MockNearbyBloc();
    when(() => nearbyBloc.state).thenReturn(const NearbyDriversState());
    final bookingBloc = _MockBookingBloc();
    when(() => bookingBloc.state).thenReturn(const BookingState());
    final rideOptionsBloc = MockRideOptionsBloc();
    when(() => rideOptionsBloc.state).thenReturn(const RideOptionsState());
    final shortcutsBloc = _MockShortcutsBloc();
    when(() => shortcutsBloc.state).thenReturn(
      const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    );
    sl
      ..registerSingleton<Clock>(FakeClock())
      ..registerFactory<BookingBloc>(() => bookingBloc)
      ..registerFactory<RideOptionsBloc>(() => rideOptionsBloc)
      ..registerFactory<CheckoutBloc>(idleCheckout)
      ..registerFactory<PlaceShortcutsBloc>(() => shortcutsBloc)
      ..registerFactory<LocationBloc>(() => locationBloc)
      ..registerFactory<NearbyDriversBloc>(() => nearbyBloc)
      ..registerFactory(
        () => PhoneEntryBloc(
          sendOtp: _MockSendOtp(),
          validator: const PhoneNumberValidator(),
        ),
      )
      ..registerFactory(
        () => OtpVerifyBloc(
          getPendingOtpChallenge: getPending,
          verifyOtp: _MockVerifyOtp(),
          sendOtp: _MockSendOtp(),
          ticker: const _SilentTicker(),
        ),
      )
      ..registerFactory(() => RoleSelectCubit(setUserRole: _MockSetUserRole()))
      ..registerFactory(
        () => ProfileFormBloc(
          _MockSaveProfile(),
          _MockPickPhoto(),
          const ProfileValidator(),
        ),
      );

    current = unknown;
    states = StreamController<AuthState>.broadcast();
    authBloc = _MockAuthBloc();
    when(() => authBloc.state).thenAnswer((_) => current);
    when(() => authBloc.stream).thenAnswer((_) => states.stream);

    currentProfile = const UserProfileState();
    profileStates = StreamController<UserProfileState>.broadcast();
    profileBloc = _MockProfileBloc();
    when(() => profileBloc.state).thenAnswer((_) => currentProfile);
    when(() => profileBloc.stream).thenAnswer((_) => profileStates.stream);

    final prefs = _MockPreferences();
    when(() => prefs.onboardingSeen).thenReturn(true);

    // Same wiring as bootstrap.dart.
    refresh = appRefreshListenable(
      authBloc: authBloc,
      profileBloc: profileBloc,
    );
    router = createAppRouter(
      refreshListenable: refresh,
      guards: appGuards(
        authBloc: authBloc,
        profileBloc: profileBloc,
        prefs: prefs,
      ),
    );
  });

  tearDown(() async {
    router.dispose();
    await states.close();
    await profileStates.close();
    await sl.reset();
  });

  Future<void> emit(WidgetTester tester, AuthState state) async {
    current = state;
    states.add(state);
    await tester.pumpAndSettle();
  }

  Future<void> emitProfile(WidgetTester tester, UserProfileState state) async {
    currentProfile = state;
    profileStates.add(state);
    await tester.pumpAndSettle();
  }

  testWidgets('auth and profile state drive the whole redirect flow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserProfileBloc>.value(value: profileBloc),
        ],
        child: MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Session still loading: stay on the splash.
    expect(find.byType(SplashPage), findsOneWidget);

    await emit(tester, unauthenticated);
    expect(find.byType(PhoneEntryPage), findsOneWidget);

    router.go(Routes.otpVerify);
    await tester.pumpAndSettle();
    expect(find.byType(OtpVerifyPage), findsOneWidget);

    // Signed in but the profile is still loading: back to the splash.
    await emit(tester, authenticated);
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.byType(OtpVerifyPage), findsNothing);

    await emitProfile(tester, profileLoading);
    expect(find.byType(SplashPage), findsOneWidget);

    // Profile without a role: role select.
    await emitProfile(tester, needsRole);
    expect(find.byType(RoleSelectPage), findsOneWidget);

    // Role saved but no details yet: profile setup.
    await emitProfile(tester, riderProfile);
    expect(find.byType(ProfileSetupPage), findsOneWidget);
    expect(find.byType(RoleSelectPage), findsNothing);
    expect(find.text('Tell us about you'), findsOneWidget);

    // Details saved: the matching home.
    await emitProfile(tester, riderComplete);
    expect(find.byType(RiderHomePage), findsOneWidget);
    expect(find.byType(ProfileSetupPage), findsNothing);

    await emit(tester, unauthenticated);
    await emitProfile(tester, const UserProfileState());
    expect(find.byType(PhoneEntryPage), findsOneWidget);
    expect(find.byType(RiderHomePage), findsNothing);
  });
}
