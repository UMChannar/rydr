import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_home_view.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';

class _MockLocationBloc extends MockBloc<LocationEvent, LocationState>
    implements LocationBloc {}

class _MockNearbyBloc extends MockBloc<NearbyDriversEvent, NearbyDriversState>
    implements NearbyDriversBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

NearbyDriver _driver(int i) => NearbyDriver(
  id: 'd$i',
  position: Coordinates(33.69 + i * 0.001, 73.06),
  bearing: i * 30.0,
  rideType: RideType.economy,
);

void main() {
  const point = Coordinates(33.7, 73.1);
  late _MockLocationBloc location;
  late _MockNearbyBloc nearby;
  late _MockProfileBloc profile;
  late _MockAuthBloc auth;

  setUpAll(() {
    registerFallbackValue(const LocationCheckRequested());
    registerFallbackValue(
      const NearbyDriversSubscriptionRequested(Coordinates(0, 0)),
    );
  });

  setUp(() {
    location = _MockLocationBloc();
    nearby = _MockNearbyBloc();
    profile = _MockProfileBloc();
    auth = _MockAuthBloc();
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.granted, position: point),
    );
    when(() => nearby.state).thenReturn(
      NearbyDriversState(
        status: NearbyDriversStatus.success,
        center: point,
        drivers: [for (var i = 0; i < 6; i++) _driver(i)],
      ),
    );
    when(() => profile.state).thenReturn(
      const UserProfileState(
        status: UserProfileStatus.success,
        uid: 'uid-1',
        profile: completeRiderProfile,
      ),
    );
    when(() => auth.state).thenReturn(const AuthState());
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) async {
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocationBloc>.value(value: location),
          BlocProvider<NearbyDriversBloc>.value(value: nearby),
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
        ],
        child: RiderHomeView(
          period: GreetingPeriod.evening,
          tileProvider: FakeTileProvider(),
        ),
      ),
      dark: dark,
      textScale: textScale,
    );
    await tester.pump();
  }

  testWidgets('shows a spinner while the location check runs', (tester) async {
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.checking),
    );
    await pump(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Where to?'), findsNothing);
  });

  testWidgets('a failure shows the error and retry re-checks', (tester) async {
    when(() => location.state).thenReturn(
      const LocationState(
        status: LocationStatus.failure,
        failure: UnexpectedFailure(),
      ),
    );
    await pump(tester);

    expect(
      find.text("We couldn't get your location. Please try again."),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    verify(() => location.add(const LocationCheckRequested())).called(1);
  });

  testWidgets('denied shows the permission ask view', (tester) async {
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.denied),
    );
    await pump(tester);

    expect(find.text('Allow location access'), findsOneWidget);
    expect(find.text('Where to?'), findsNothing);
  });

  testWidgets('the map shows the sheet, greeting, pill and attribution', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Where to?'), findsOneWidget);
    expect(find.text('Good evening, Sara'), findsOneWidget);
    expect(find.text('Search destination'), findsOneWidget);
    expect(find.text('6 drivers nearby'), findsOneWidget);
    expect(find.byType(RichAttributionWidget), findsOneWidget);
    expect(find.byTooltip('Menu'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsOneWidget);
    expect(find.byTooltip('Recenter on my location'), findsOneWidget);
    expect(find.text('Finding your location…'), findsNothing);
    expect(find.text('Location off · Turn on'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without a fix the map shows the finding-location chip', (
    tester,
  ) async {
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.granted),
    );
    await pump(tester);

    expect(find.text('Finding your location…'), findsOneWidget);
  });

  testWidgets('reduced motion swaps the finding spinner for a static icon', (
    tester,
  ) async {
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.granted),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester);

    expect(find.text('Finding your location…'), findsOneWidget);
    expect(find.byIcon(Icons.location_searching), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('tapping the search row says search is coming', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Search destination'));
    await tester.pump();

    expect(
      find.text('Destination search is coming in the next update.'),
      findsOneWidget,
    );
  });

  testWidgets('the location-off chip reopens the prompt', (tester) async {
    when(() => location.state).thenReturn(
      const LocationState(
        status: LocationStatus.denied,
        promptDismissed: true,
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Location off · Turn on'));
    verify(() => location.add(const LocationPromptReopened())).called(1);
  });

  testWidgets('recenter without a fix and location off reopens the prompt', (
    tester,
  ) async {
    when(() => location.state).thenReturn(
      const LocationState(
        status: LocationStatus.denied,
        promptDismissed: true,
      ),
    );
    await pump(tester);

    await tester.tap(find.byTooltip('Recenter on my location'));
    verify(() => location.add(const LocationPromptReopened())).called(1);
  });

  testWidgets('the drivers pill retries after a failure', (tester) async {
    when(() => nearby.state).thenReturn(
      const NearbyDriversState(
        status: NearbyDriversStatus.failure,
        failure: ServerFailure(),
        center: point,
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Drivers unavailable · Retry'));
    verify(() => nearby.add(any())).called(1);
  });

  testWidgets('the menu button opens the drawer with sign out', (tester) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign out'));
    verify(() => auth.add(const AuthSignOutRequested())).called(1);
  });

  testWidgets('the recenter button clears the attribution button', (
    tester,
  ) async {
    await pump(tester);

    final recenter = tester.getRect(find.byTooltip('Recenter on my location'));
    final attribution = tester.getRect(
      find.descendant(
        of: find.byType(RichAttributionWidget),
        matching: find.byType(IconButton),
      ),
    );
    expect(recenter.overlaps(attribution), isFalse);
  });

  testWidgets('a fix that predates the map still subscribes drivers', (
    tester,
  ) async {
    when(() => nearby.state).thenReturn(const NearbyDriversState());
    await pump(tester);

    verify(
      () => nearby.add(const NearbyDriversSubscriptionRequested(point)),
    ).called(1);
  });

  testWidgets('no subscribe on mount when drivers already follow the fix', (
    tester,
  ) async {
    await pump(tester);

    verifyNever(() => nearby.add(any()));
  });

  testWidgets('the first fix subscribes drivers once, later fixes do not', (
    tester,
  ) async {
    const fixA = Coordinates(33.8, 73.2);
    const fixB = Coordinates(33.9, 73.3);
    const noFix = LocationState(status: LocationStatus.granted);
    when(() => location.state).thenReturn(noFix);
    when(() => nearby.state).thenReturn(const NearbyDriversState());
    whenListen(
      location,
      Stream.fromIterable(const [
        LocationState(status: LocationStatus.granted, position: fixA),
        LocationState(status: LocationStatus.granted, position: fixB),
      ]),
      initialState: noFix,
    );
    await pump(tester);
    await tester.pump();

    verify(
      () => nearby.add(const NearbyDriversSubscriptionRequested(fixA)),
    ).called(1);
    verifyNever(
      () => nearby.add(const NearbyDriversSubscriptionRequested(fixB)),
    );
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp with 1.3 text, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);
      expect(tester.takeException(), isNull);
      expect(find.text('Where to?'), findsOneWidget);
    });
  }
}
