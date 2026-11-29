import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/app.dart';
import 'package:rydr/core/database/user_data_cleaner.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/app_guards.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/services/photo_picker.dart';
import 'package:rydr/core/services/photo_source.dart';
import 'package:rydr/core/storage/preferences_service.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/auth/auth_injection.dart';
import 'package:rydr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rydr/features/auth/data/datasources/simulated_auth_remote_data_source.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/pages/phone_entry_page.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/driver/presentation/pages/driver_home_page.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/onboarding/onboarding_injection.dart';
import 'package:rydr/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:rydr/features/onboarding/presentation/pages/role_select_page.dart';
import 'package:rydr/features/profile/presentation/pages/profile_setup_page.dart';
import 'package:rydr/features/profile/data/datasources/simulated_user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/profile_injection.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_clock.dart';
import '../../helpers/fake_secure_storage.dart';

class _NoPhotoPicker implements PhotoPicker {
  @override
  Future<String?> pick(PhotoSource source) async => null;
}

class _SilentTicker extends Ticker {
  const _SilentTicker();

  @override
  Stream<int> countdown(
    int from, {
    Duration interval = const Duration(seconds: 1),
  }) => const Stream<int>.empty();
}

class _MockDriverBloc
    extends MockBloc<DriverAvailabilityEvent, DriverAvailabilityState>
    implements DriverAvailabilityBloc {}

class _MockIncomingBloc
    extends MockBloc<IncomingRequestEvent, IncomingRequestState>
    implements IncomingRequestBloc {}

class _MockEarningsBloc extends MockBloc<EarningsEvent, EarningsState>
    implements EarningsBloc {}

class _NoopCleaner implements UserDataCleaner {
  @override
  Future<void> clearUserTables() async {}
}

void main() {
  // Survives a "relaunch": the same storage and preferences back every launch.
  late FakeSecureStorage storage;
  late GoRouter router;
  late List<String> visited;

  setUp(() {
    // The driver map's default tile provider asks for a cache folder.
    final cacheDir = Directory.systemTemp.createTempSync('rydr_router_test_');
    addTearDown(() => cacheDir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => cacheDir.path,
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          ),
    );
    SharedPreferences.setMockInitialValues({});
    storage = FakeSecureStorage();
  });

  tearDown(() => sl.reset());

  /// Lets the blocs' async work run. The blocs are created inside `runAsync`,
  /// in the real zone. This is a test-environment limit, not an app bug:
  /// bloc_concurrency's `restartable()` uses stream_transform's `switchLatest`,
  /// which awaits `cancel()` on bloc's sync broadcast controller. That future
  /// completes in the root zone, and FakeAsync never flushes root-zone
  /// microtasks, so the handler stays paused until a real event-loop turn.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  /// Boots the real blocs, guards and pages like `bootstrap` does, with the
  /// simulated datasources at zero latency.
  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final (authBloc, profileBloc) = (await tester.runAsync(() async {
      await sl.reset();
      sl.allowReassignment = true;
      final prefs = SharedPreferencesService(
        await SharedPreferences.getInstance(),
      );
      sl
        ..registerSingleton<AppLogger>(AppLogger())
        ..registerSingleton<Clock>(FakeClock())
        ..registerSingleton<Ticker>(const _SilentTicker())
        ..registerSingleton<PreferencesService>(prefs)
        ..registerSingleton<SecureStorageService>(storage)
        ..registerSingleton<PhotoPicker>(_NoPhotoPicker())
        ..registerSingleton<UserDataCleaner>(_NoopCleaner());
      registerAuthFeature(sl);
      registerProfileFeature(sl);
      registerOnboardingFeature(sl);
      sl
        ..registerFactory<DriverAvailabilityBloc>(() {
          final bloc = _MockDriverBloc();
          when(() => bloc.state).thenReturn(const DriverAvailabilityState());
          return bloc;
        })
        ..registerFactory<IncomingRequestBloc>(() {
          final bloc = _MockIncomingBloc();
          when(() => bloc.state).thenReturn(const IncomingRequestState());
          return bloc;
        })
        ..registerFactory<EarningsBloc>(() {
          final bloc = _MockEarningsBloc();
          when(() => bloc.state).thenReturn(const EarningsState());
          return bloc;
        })
        ..registerLazySingleton<AuthRemoteDataSource>(
          () => SimulatedAuthRemoteDataSource(
            secureStorage: sl(),
            clock: sl(),
            latency: Duration.zero,
          ),
        )
        ..registerLazySingleton<UserProfileRemoteDataSource>(
          () => SimulatedUserProfileRemoteDataSource(
            secureStorage: sl(),
            documentsPath: () async => Directory.systemTemp.path,
            latency: Duration.zero,
          ),
        );

      final authBloc = sl<AuthBloc>()..add(const AuthSubscriptionRequested());
      final profileBloc = sl<UserProfileBloc>()
        ..add(const UserProfileSubscriptionRequested());
      router = createAppRouter(
        refreshListenable: appRefreshListenable(
          authBloc: authBloc,
          profileBloc: profileBloc,
        ),
        guards: appGuards(
          authBloc: authBloc,
          profileBloc: profileBloc,
          prefs: prefs,
        ),
      );
      return (authBloc, profileBloc);
    }))!;
    visited = [];
    router.routerDelegate.addListener(
      () => visited.add(router.routerDelegate.currentConfiguration.uri.path),
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<UserProfileBloc>.value(value: profileBloc),
        ],
        child: RydrApp(router: router),
      ),
    );
    await settle(tester);
  }

  /// Tears the app down the way closing it would.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    router.dispose();
    await tester.runAsync(sl.reset);
  }

  Future<void> signIn(WidgetTester tester, String nationalNumber) async {
    await tester.enterText(find.byType(TextField), nationalNumber);
    await tester.pump();
    await tester.tap(find.text('Send code'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
  }

  /// Opens the menu drawer and taps Sign out.
  Future<void> signOut(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await settle(tester);
  }

  testWidgets('first launch to the driver home, then relaunch and sign out', (
    tester,
  ) async {
    await launch(tester);

    // First launch: the slides.
    expect(find.byType(OnboardingPage), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get started'));
    await settle(tester);
    expect(find.byType(PhoneEntryPage), findsOneWidget);

    // Sign in, pick a role.
    await signIn(tester, '3001234567');
    expect(find.byType(RoleSelectPage), findsOneWidget);
    await tester.tap(find.text('I want to drive'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as driver'));
    await settle(tester);

    // A role alone is not enough: the two-step driver profile comes next.
    expect(find.byType(ProfileSetupPage), findsOneWidget);
    expect(visited.last, Routes.profileSetup);
    expect(find.text('DRIVER SETUP · STEP 1 OF 2'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Imran Khalid');
    await tester.enterText(find.byType(TextField).at(1), '6110148291735');
    await tester.enterText(find.byType(TextField).at(2), 'ict-2019-88214');
    await tester.ensureVisible(find.text('Next: your vehicle'));
    await tester.tap(find.text('Next: your vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('DRIVER SETUP · STEP 2 OF 2'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Toyota');
    await tester.enterText(find.byType(TextField).at(1), 'Corolla');
    await tester.enterText(find.byType(TextField).at(2), 'leb 4821');
    await tester.ensureVisible(find.text('Finish setup'));
    await tester.tap(find.text('Finish setup'));
    await settle(tester);

    expect(find.byType(DriverHomePage), findsOneWidget);
    expect(find.text('White Toyota Corolla · LEB 4821'), findsOneWidget);
    expect(find.text('Go online'), findsOneWidget);
    expect(visited.last, Routes.driverHome);

    // Relaunch with the same storage: straight to the driver home.
    await close(tester);
    await launch(tester);
    expect(find.byType(DriverHomePage), findsOneWidget);
    expect(visited, isNot(contains(Routes.roleSelect)));
    expect(visited, isNot(contains(Routes.onboarding)));

    // Sign out: the phone screen, never the slides again.
    await signOut(tester);
    expect(find.byType(PhoneEntryPage), findsOneWidget);
    expect(visited, isNot(contains(Routes.onboarding)));

    // The same phone remembers its role.
    await signIn(tester, '3001234567');
    expect(find.byType(DriverHomePage), findsOneWidget);
    expect(visited.last, Routes.driverHome);
    expect(visited, isNot(contains(Routes.roleSelect)));

    // Another phone is a new user and must pick a role.
    await signOut(tester);
    await signIn(tester, '3009999999');
    expect(find.byType(RoleSelectPage), findsOneWidget);
    expect(visited.last, Routes.roleSelect);
  });
}
