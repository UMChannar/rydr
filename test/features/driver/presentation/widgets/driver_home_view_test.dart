import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_home_view.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';

class _MockDriverBloc
    extends MockBloc<DriverAvailabilityEvent, DriverAvailabilityState>
    implements DriverAvailabilityBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  const position = Coordinates(33.7, 73.05);
  late _MockDriverBloc driver;
  late _MockProfileBloc profile;
  late _MockAuthBloc auth;

  setUpAll(() {
    registerFallbackValue(const DriverOfflineRequested());
  });

  void stubProfile(UserProfile value) => when(() => profile.state).thenReturn(
    UserProfileState(
      status: UserProfileStatus.success,
      uid: value.uid,
      profile: value,
    ),
  );

  setUp(() {
    driver = _MockDriverBloc();
    profile = _MockProfileBloc();
    auth = _MockAuthBloc();
    when(() => driver.state).thenReturn(const DriverAvailabilityState());
    when(() => auth.state).thenReturn(const AuthState());
    stubProfile(completeDriverProfile);
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) async {
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<DriverAvailabilityBloc>.value(value: driver),
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
        ],
        child: DriverHomeView(tileProvider: FakeTileProvider()),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    // The online halo pulses forever, so a fixed pump instead of settle.
    await tester.pump(const Duration(milliseconds: 400));
  }

  const online = DriverAvailabilityState(
    status: DriverAvailabilityStatus.online,
    driverId: 'uid-1',
    rideType: RideType.economy,
    position: position,
  );

  FilledButton filledButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('offline shows the offline status and Go online', (tester) async {
    await pump(tester);

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('Go online to start receiving trips'), findsOneWidget);
    expect(find.text('Go online'), findsOneWidget);
    expect(find.text('Go offline'), findsNothing);
    expect(filledButton(tester).onPressed, isNotNull);
  });

  testWidgets('shows the vehicle and dashes for the stats', (tester) async {
    await pump(tester);

    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('White Toyota Corolla · LEB 4821'), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4));
    expect(
      find.bySemanticsLabel('Trips, Not available yet'),
      findsOneWidget,
    );
  });

  testWidgets('tapping Go online asks to go online as this driver', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Go online'));

    verify(
      () => driver.add(const DriverOnlineRequested('uid-1', RideType.economy)),
    ).called(1);
  });

  testWidgets('online shows the online status and Go offline', (tester) async {
    when(() => driver.state).thenReturn(online);
    await pump(tester);

    expect(find.text("You're online"), findsOneWidget);
    expect(find.text('Looking for trips nearby'), findsOneWidget);
    expect(find.text('Go offline'), findsOneWidget);
    expect(find.byType(OutlinedButton), findsOneWidget);

    await tester.tap(find.text('Go offline'));
    verify(() => driver.add(const DriverOfflineRequested())).called(1);
  });

  testWidgets('going online disables the toggle', (tester) async {
    when(() => driver.state).thenReturn(
      const DriverAvailabilityState(
        status: DriverAvailabilityStatus.goingOnline,
        driverId: 'uid-1',
        rideType: RideType.economy,
      ),
    );
    await pump(tester);

    expect(find.text('Going online…'), findsOneWidget);
    expect(find.text('Go online'), findsOneWidget);
    expect(filledButton(tester).onPressed, isNull);
  });

  testWidgets('the toggle is disabled without driver details', (tester) async {
    stubProfile(testProfileDriver);
    await pump(tester);

    expect(filledButton(tester).onPressed, isNull);
    expect(find.text('Economy'), findsNothing);
  });

  testWidgets('a location problem shows a message with a Settings action', (
    tester,
  ) async {
    whenListen(
      driver,
      Stream.value(
        const DriverAvailabilityState(
          locationProblem: DriverLocationProblem.servicesOff,
        ),
      ),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(find.text('Turn on your device location to go online.'), findsOne);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    verify(
      () => driver.add(
        const DriverLocationSettingsRequested(LocationSettingsTarget.device),
      ),
    ).called(1);
  });

  testWidgets('blocked permission points to the app settings', (tester) async {
    whenListen(
      driver,
      Stream.value(
        const DriverAvailabilityState(
          locationProblem: DriverLocationProblem.permissionBlocked,
        ),
      ),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(
      find.text('Allow location to go online and receive trips.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Settings'));
    verify(
      () => driver.add(
        const DriverLocationSettingsRequested(LocationSettingsTarget.app),
      ),
    ).called(1);
  });

  testWidgets('a failure shows its message', (tester) async {
    whenListen(
      driver,
      Stream.value(const DriverAvailabilityState(failure: ServerFailure())),
      initialState: const DriverAvailabilityState(),
    );
    await pump(tester);

    expect(find.text(const ServerFailure().message), findsOneWidget);
  });

  testWidgets('the menu button opens the drawer', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    expect(find.text('Sign out'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final isOnline in [false, true]) {
      for (final size in const [Size(360, 640), Size(360, 740)]) {
        testWidgets(
          'no overflow at ${size.width.toInt()}x${size.height.toInt()}, '
          '1.3 text, dark=$dark, online=$isOnline',
          (tester) async {
            if (isOnline) when(() => driver.state).thenReturn(online);
            await pump(tester, dark: dark, textScale: 1.3, size: size);

            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
