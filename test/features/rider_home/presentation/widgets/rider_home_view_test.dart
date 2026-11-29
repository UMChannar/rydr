import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_header.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_sheet.dart';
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
import '../../../booking/booking_fixtures.dart';
import '../../../profile/profile_fixtures.dart';

class _MockLocationBloc extends MockBloc<LocationEvent, LocationState>
    implements LocationBloc {}

class _MockNearbyBloc extends MockBloc<NearbyDriversEvent, NearbyDriversState>
    implements NearbyDriversBloc {}

class _MockProfileBloc extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockBookingBloc extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

class _MockShortcutsBloc
    extends MockBloc<PlaceShortcutsEvent, PlaceShortcutsState>
    implements PlaceShortcutsBloc {}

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
  late _MockBookingBloc booking;
  late MockRideOptionsBloc rideOptions;
  late _MockShortcutsBloc shortcuts;

  setUpAll(() {
    registerFallbackValue(const LocationCheckRequested());
    registerFallbackValue(
      const NearbyDriversSubscriptionRequested(Coordinates(0, 0)),
    );
    registerFallbackValue(const BookingCleared());
  });

  setUp(() {
    location = _MockLocationBloc();
    nearby = _MockNearbyBloc();
    profile = _MockProfileBloc();
    auth = _MockAuthBloc();
    booking = _MockBookingBloc();
    rideOptions = MockRideOptionsBloc();
    when(() => rideOptions.state).thenReturn(const RideOptionsState());
    shortcuts = _MockShortcutsBloc();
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
    when(() => booking.state).thenReturn(const BookingState());
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    );
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => RiderHomeView(
            period: GreetingPeriod.evening,
            tileProvider: FakeTileProvider(),
          ),
        ),
        GoRoute(
          path: '/rider/dashboard',
          builder: (_, _) => const Scaffold(body: Text('dashboard page')),
        ),
        GoRoute(
          path: '/rider/search/:target',
          builder: (_, state) => Scaffold(
            body: Text('search ${state.pathParameters['target']}'),
          ),
        ),
        GoRoute(
          path: '/rider/pick-on-map/:target',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.pop(centaurus),
              child: Text('pick ${state.pathParameters['target']}'),
            ),
          ),
        ),
      ],
    );
    await tester.pumpLocalizedRouter(
      router,
      wrap: (child) => MultiBlocProvider(
        providers: [
          BlocProvider<LocationBloc>.value(value: location),
          BlocProvider<NearbyDriversBloc>.value(value: nearby),
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<BookingBloc>.value(value: booking),
          BlocProvider<RideOptionsBloc>.value(value: rideOptions),
          BlocProvider<CheckoutBloc>(create: (_) => idleCheckout()),
          BlocProvider<PlaceShortcutsBloc>.value(value: shortcuts),
        ],
        child: child,
      ),
      dark: dark,
      textScale: textScale,
      size: size,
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

  testWidgets('tapping the search row opens the drop-off search', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Search destination'));
    await tester.pumpAndSettle();

    expect(find.text('search dropoff'), findsOneWidget);
  });

  testWidgets('the Map button picks a drop-off on the map', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('pick dropoff'), findsOneWidget);
    await tester.tap(find.text('pick dropoff'));
    await tester.pumpAndSettle();

    verify(
      () =>
          booking.add(const BookingPlaceChosen(PlaceTarget.dropoff, centaurus)),
    ).called(1);
  });

  testWidgets('the sheet shows Home, Work and two recent places', (
    tester,
  ) async {
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.success,
        home: SavedPlace(
          id: 'h',
          kind: SavedPlaceKind.home,
          place: faisalMosque,
        ),
        recents: [centaurus, faisalMosque, centaurus],
      ),
    );
    await pump(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsNWidgets(2));
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Tap to set'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
  });

  testWidgets('choosing a recent sets the drop-off', (tester) async {
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(
        status: PlaceShortcutsStatus.success,
        recents: [centaurus],
      ),
    );
    await pump(tester);

    await tester.tap(find.text('Centaurus Mall'));

    verify(
      () =>
          booking.add(const BookingPlaceChosen(PlaceTarget.dropoff, centaurus)),
    ).called(1);
  });

  testWidgets('an unset Work card opens the search for Work', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Work'));
    await tester.pumpAndSettle();

    expect(find.text('search work'), findsOneWidget);
  });

  testWidgets('a GPS fix is forwarded to the trip draft', (tester) async {
    const fix = Coordinates(33.8, 73.2);
    const noFix = LocationState(status: LocationStatus.granted);
    when(() => location.state).thenReturn(noFix);
    whenListen(
      location,
      Stream.fromIterable(const [
        LocationState(status: LocationStatus.granted, position: fix),
      ]),
      initialState: noFix,
    );
    await pump(tester);
    await tester.pump();

    verify(
      () => booking.add(const BookingCurrentPositionChanged(fix)),
    ).called(1);
  });

  testWidgets('a fix that predates the view is forwarded once on mount', (
    tester,
  ) async {
    await pump(tester);

    verify(
      () => booking.add(const BookingCurrentPositionChanged(point)),
    ).called(1);
  });

  group('with a drop-off chosen', () {
    // Close to the map centre, so its pin is inside the viewport.
    const nearby = Place(
      id: 'seed:near',
      name: 'Nearby Cafe',
      address: 'Next door',
      coordinates: Coordinates(33.701, 73.101),
    );
    const nearbyPickup = Place(
      id: 'seed:near-pickup',
      name: 'Nearby Gate',
      address: 'Next door',
      coordinates: Coordinates(33.699, 73.099),
    );

    setUp(() {
      when(() => booking.state).thenReturn(
        const BookingState(
          currentPosition: point,
          pickup: Place(
            id: BookingBloc.currentPlaceId,
            name: '',
            address: '',
            coordinates: point,
          ),
          dropoff: nearby,
        ),
      );
    });

    Future<void> expandSheet(WidgetTester tester) async {
      await tester.tap(find.byType(TripSheetHeader));
      await tester.pumpAndSettle();
    }

    testWidgets('the trip summary replaces the Where to sheet', (
      tester,
    ) async {
      await pump(tester);
      await tester.pumpAndSettle();

      expect(find.byType(TripSummarySheet), findsOneWidget);
      expect(find.text('Where to?'), findsNothing);
      expect(find.byType(LocationPin), findsOneWidget);
      expect(find.text('Nearby Cafe'), findsNothing);

      await expandSheet(tester);

      expect(find.text('Choose a ride'), findsOneWidget);
      expect(find.text('Nearby Cafe'), findsOneWidget);
    });

    testWidgets('a chosen pickup gets its own pin', (tester) async {
      when(() => booking.state).thenReturn(
        const BookingState(
          pickup: nearbyPickup,
          pickupSource: PickupSource.chosen,
          dropoff: nearby,
        ),
      );
      await pump(tester);

      expect(find.byType(LocationPin), findsNWidgets(2));
    });

    testWidgets('back on the collapsed sheet clears the trip', (tester) async {
      await pump(tester);
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      verify(() => booking.add(const BookingCleared())).called(1);
    });

    testWidgets('back on the expanded sheet collapses it first', (
      tester,
    ) async {
      await pump(tester);
      await tester.pumpAndSettle();
      await expandSheet(tester);
      expect(find.text('Choose a ride'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      verifyNever(() => booking.add(const BookingCleared()));
      expect(find.text('Choose a ride'), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      verify(() => booking.add(const BookingCleared())).called(1);
    });

    testWidgets('recenter and attribution stay above the collapsed sheet', (
      tester,
    ) async {
      await pump(tester);
      await tester.pumpAndSettle();

      final header = tester.getRect(find.byType(TripSheetHeader));
      final recenter = tester.getRect(
        find.byTooltip('Recenter on my location'),
      );
      final attribution = tester.getRect(
        find.descendant(
          of: find.byType(RichAttributionWidget),
          matching: find.byType(IconButton),
        ),
      );
      expect(recenter.bottom, lessThanOrEqualTo(header.top));
      expect(attribution.bottom, lessThanOrEqualTo(header.top));
      expect(recenter.overlaps(attribution), isFalse);
    });

    testWidgets('expanded, the attribution stays and recenter hides', (
      tester,
    ) async {
      await pump(tester, size: const Size(360, 640));
      await tester.pumpAndSettle();
      await expandSheet(tester);

      final header = tester.getRect(find.byType(TripSheetHeader));
      final attribution = tester.getRect(
        find.descendant(
          of: find.byType(RichAttributionWidget),
          matching: find.byType(IconButton),
        ),
      );
      expect(attribution.bottom, lessThanOrEqualTo(header.top));
      expect(attribution.top, greaterThanOrEqualTo(0));
      final opacity = tester.widget<AnimatedOpacity>(
        find.ancestor(
          of: find.byTooltip('Recenter on my location'),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(opacity.opacity, 0);
    });

    for (final size in const [Size(360, 640), Size(360, 740)]) {
      for (final expanded in const [false, true]) {
        testWidgets('no overflow at ${size.width.toInt()}x'
            '${size.height.toInt()}, 1.3 text, dark, '
            '${expanded ? 'expanded' : 'collapsed'}', (tester) async {
          await pump(tester, dark: true, textScale: 1.3, size: size);
          await tester.pumpAndSettle();
          if (expanded) await expandSheet(tester);

          expect(tester.takeException(), isNull);
        });
      }
    }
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

  testWidgets('the Your dashboard entry closes the drawer and opens it', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Your dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('dashboard page'), findsOneWidget);
    expect(find.text('Sign out'), findsNothing);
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
