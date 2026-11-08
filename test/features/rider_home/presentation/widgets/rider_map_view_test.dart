import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_state.dart';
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

void main() {
  // At 1.5x text the trip summary is taller than the Where to sheet when Home
  // and recents are missing, so the map shrinks after the swap and a fit that
  // ran before the next frame would aim at the old, larger map. With shortcuts
  // the map grows instead.
  for (final shortcutsShown in const [true, false]) {
    testWidgets('choosing a drop-off fits both pins in view '
        '${shortcutsShown ? 'with' : 'without'} shortcuts', (tester) async {
      const pickup = Place(
        id: BookingBloc.currentPlaceId,
        name: '',
        address: '',
        coordinates: blueArea,
      );
      const start = BookingState(currentPosition: blueArea, pickup: pickup);
      final trip = start.copyWith(dropoff: faisalMosque);

      final location = _MockLocationBloc();
      final nearby = _MockNearbyBloc();
      final profile = _MockProfileBloc();
      final auth = _MockAuthBloc();
      final booking = _MockBookingBloc();
      final shortcuts = _MockShortcutsBloc();
      when(() => location.state).thenReturn(
        const LocationState(
          status: LocationStatus.granted,
          position: blueArea,
        ),
      );
      when(() => nearby.state).thenReturn(
        const NearbyDriversState(
          status: NearbyDriversStatus.success,
          center: blueArea,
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
      when(() => shortcuts.state).thenReturn(
        shortcutsShown
            ? const PlaceShortcutsState(
                status: PlaceShortcutsStatus.success,
                home: SavedPlace(
                  id: 'h',
                  kind: SavedPlaceKind.home,
                  place: centaurus,
                ),
                recents: [centaurus, faisalMosque],
              )
            : const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
      );
      final emissions = StreamController<BookingState>();
      addTearDown(emissions.close);
      whenListen(booking, emissions.stream, initialState: start);
      final rideOptions = MockRideOptionsBloc();
      when(() => rideOptions.state).thenReturn(const RideOptionsState());

      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => RiderHomeView(
              period: GreetingPeriod.evening,
              tileProvider: FakeTileProvider(),
            ),
          ),
        ],
      );
      await tester.pumpLocalizedRouter(
        router,
        textScale: 1.5,
        wrap: (child) => MultiBlocProvider(
          providers: [
            BlocProvider<LocationBloc>.value(value: location),
            BlocProvider<NearbyDriversBloc>.value(value: nearby),
            BlocProvider<UserProfileBloc>.value(value: profile),
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<BookingBloc>.value(value: booking),
            BlocProvider<RideOptionsBloc>.value(value: rideOptions),
            BlocProvider<PlaceShortcutsBloc>.value(value: shortcuts),
          ],
          child: child,
        ),
      );
      await tester.pumpAndSettle();

      when(() => booking.state).thenReturn(trip);
      emissions.add(trip);
      await tester.pumpAndSettle();

      final camera = tester
          .widget<FlutterMap>(find.byType(FlutterMap))
          .mapController!
          .camera;
      final mapSize = tester.getSize(find.byType(FlutterMap));
      // The ride options sheet is tall, so the map is small at 1.5x text.
      expect(camera.zoom, greaterThanOrEqualTo(10));
      for (final point in [blueArea, faisalMosque.coordinates]) {
        final offset = camera.latLngToScreenOffset(point.toLatLng());
        expect(offset.dx, inInclusiveRange(0, mapSize.width));
        expect(offset.dy, inInclusiveRange(0, mapSize.height));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a route that arrives is fitted into view with both pins', (
    tester,
  ) async {
    const pickup = Place(
      id: BookingBloc.currentPlaceId,
      name: '',
      address: '',
      coordinates: blueArea,
    );
    const trip = BookingState(
      currentPosition: blueArea,
      pickup: pickup,
      dropoff: faisalMosque,
    );
    const detour = Coordinates(33.62, 73.2);
    final quote = RideQuote(
      route: const TripRoute(
        distanceMeters: 20000,
        durationSeconds: 1800,
        points: [blueArea, detour, Coordinates(33.7295, 73.0372)],
      ),
      options: sampleQuote.options,
      quotedAt: sampleQuote.quotedAt,
    );

    final location = _MockLocationBloc();
    final nearby = _MockNearbyBloc();
    final profile = _MockProfileBloc();
    final auth = _MockAuthBloc();
    final booking = _MockBookingBloc();
    final shortcuts = _MockShortcutsBloc();
    final rideOptions = MockRideOptionsBloc();
    when(() => location.state).thenReturn(
      const LocationState(status: LocationStatus.granted, position: blueArea),
    );
    when(() => nearby.state).thenReturn(
      const NearbyDriversState(
        status: NearbyDriversStatus.success,
        center: blueArea,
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
    when(() => booking.state).thenReturn(trip);
    when(() => shortcuts.state).thenReturn(
      const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    );
    const loading = RideOptionsState(status: RideOptionsStatus.loading);
    final success = RideOptionsState(
      status: RideOptionsStatus.success,
      quote: quote,
    );
    final emissions = StreamController<RideOptionsState>();
    addTearDown(emissions.close);
    whenListen(rideOptions, emissions.stream, initialState: loading);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => RiderHomeView(
            period: GreetingPeriod.evening,
            tileProvider: FakeTileProvider(),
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
          BlocProvider<PlaceShortcutsBloc>.value(value: shortcuts),
        ],
        child: child,
      ),
    );
    await tester.pumpAndSettle();

    when(() => rideOptions.state).thenReturn(success);
    emissions.add(success);
    await tester.pumpAndSettle();

    final camera = tester
        .widget<FlutterMap>(find.byType(FlutterMap))
        .mapController!
        .camera;
    final mapSize = tester.getSize(find.byType(FlutterMap));
    for (final point in [blueArea, faisalMosque.coordinates, detour]) {
      final offset = camera.latLngToScreenOffset(point.toLatLng());
      expect(offset.dx, inInclusiveRange(0, mapSize.width));
      expect(offset.dy, inInclusiveRange(0, mapSize.height));
    }
    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
