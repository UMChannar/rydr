import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/place_search_view.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';
import 'package:rydr/l10n/app_localizations.dart';

import '../../features/booking/booking_fixtures.dart';
import '../../helpers/fake_clock.dart';

class _MockLocation extends MockBloc<LocationEvent, LocationState>
    implements LocationBloc {}

class _MockNearby extends MockBloc<NearbyDriversEvent, NearbyDriversState>
    implements NearbyDriversBloc {}

class _MockBooking extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

class _MockSearch extends MockBloc<PlaceSearchEvent, PlaceSearchState>
    implements PlaceSearchBloc {}

class _MockShortcuts extends MockBloc<PlaceShortcutsEvent, PlaceShortcutsState>
    implements PlaceShortcutsBloc {}

class _MockProfile extends MockBloc<UserProfileEvent, UserProfileState>
    implements UserProfileBloc {}

class _MockAuth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late _MockProfile profile;
  late _MockAuth auth;

  setUp(() async {
    final location = _MockLocation();
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.checking),
    );
    final booking = _MockBooking();
    when(() => booking.state).thenReturn(const BookingState());
    final search = _MockSearch();
    when(() => search.state).thenReturn(const PlaceSearchState());
    final shortcuts = _MockShortcuts();
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    );
    final nearby = _MockNearby();
    when(() => nearby.state).thenReturn(const NearbyDriversState());
    profile = _MockProfile();
    when(() => profile.state).thenReturn(const UserProfileState());
    auth = _MockAuth();
    when(() => auth.state).thenReturn(const AuthState());

    final rideOptions = MockRideOptionsBloc();
    when(() => rideOptions.state).thenReturn(const RideOptionsState());

    await sl.reset();
    sl
      ..registerSingleton<Clock>(FakeClock())
      ..registerFactory<LocationBloc>(() => location)
      ..registerFactory<NearbyDriversBloc>(() => nearby)
      ..registerFactory<BookingBloc>(() => booking)
      ..registerFactory<RideOptionsBloc>(() => rideOptions)
      ..registerFactory<CheckoutBloc>(idleCheckout)
      ..registerFactory<PlaceSearchBloc>(() => search)
      ..registerFactory<PlaceShortcutsBloc>(() => shortcuts);
  });

  tearDown(() => sl.reset());

  Future<GoRouterHandle> open(WidgetTester tester, String location) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = createAppRouter(initialLocation: location);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    // The rider home shows a spinner, which never settles.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return GoRouterHandle(router);
  }

  testWidgets('the search route builds the search page over the rider home', (
    tester,
  ) async {
    await open(tester, Routes.riderSearch('dropoff'));

    expect(find.byType(PlaceSearchView), findsOneWidget);
  });

  testWidgets('every valid target resolves', (tester) async {
    for (final target in ['pickup', 'dropoff', 'home', 'work']) {
      await open(tester, Routes.riderSearch(target));

      expect(find.byType(PlaceSearchView), findsOneWidget, reason: target);
    }
  });

  testWidgets('an unknown search target goes back to the rider home', (
    tester,
  ) async {
    final handle = await open(tester, '/rider/search/bogus');

    expect(find.byType(PlaceSearchView), findsNothing);
    expect(handle.location, Routes.riderHome);
  });

  testWidgets('an unknown map-pick target goes back to the rider home', (
    tester,
  ) async {
    final handle = await open(tester, '/rider/pick-on-map/bogus');

    expect(handle.location, Routes.riderHome);
  });
}

/// The router's current location, kept apart from the router type so tests
/// read it in one place.
class GoRouterHandle {
  const GoRouterHandle(this.router);

  final GoRouter router;

  String get location =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;
}
