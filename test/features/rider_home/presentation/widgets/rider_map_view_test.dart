import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/ride_quote.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_option_card.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_sheet_header.dart';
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
import 'package:rydr/features/rider_home/presentation/widgets/rider_top_overlay.dart';
import 'package:rydr/features/rider_home/presentation/widgets/where_to_sheet.dart';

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

const _sizes = [Size(360, 640), Size(360, 740), Size(393, 852)];

const _gps = Place(
  id: BookingBloc.currentPlaceId,
  name: '',
  address: '',
  coordinates: blueArea,
);

/// About 5 km north of the pickup.
const _farDropoff = Place(
  id: 'seed:far',
  name: 'Far Place',
  address: 'North',
  coordinates: Coordinates(33.7388, 73.0652),
);

final _farQuote = RideQuote(
  route: TripRoute(
    distanceMeters: 5200,
    durationSeconds: 900,
    points: [
      blueArea,
      Coordinates(
        (blueArea.latitude + _farDropoff.coordinates.latitude) / 2,
        blueArea.longitude,
      ),
      _farDropoff.coordinates,
    ],
  ),
  options: sampleQuote.options,
  quotedAt: sampleQuote.quotedAt,
);

class _Home {
  _Home(
    this.booking,
    this.rideOptions,
    this.bookingEmissions,
    this.rideEmissions,
  );

  final _MockBookingBloc booking;
  final MockRideOptionsBloc rideOptions;
  final StreamController<BookingState> bookingEmissions;
  final StreamController<RideOptionsState> rideEmissions;
}

void main() {
  /// Mounts the home screen without a trip. [trip] is then emitted, which is
  /// how a drop-off is chosen in the app.
  Future<_Home> pumpHome(
    WidgetTester tester, {
    Size size = const Size(360, 740),
    double textScale = 1,
    bool shortcuts = false,
    RideOptionsState rideState = const RideOptionsState(),
  }) async {
    const start = BookingState(currentPosition: blueArea, pickup: _gps);
    final location = _MockLocationBloc();
    final nearby = _MockNearbyBloc();
    final profile = _MockProfileBloc();
    final auth = _MockAuthBloc();
    final booking = _MockBookingBloc();
    final placeShortcuts = _MockShortcutsBloc();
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
    when(() => placeShortcuts.state).thenReturn(
      shortcuts
          ? const PlaceShortcutsState(
              status: PlaceShortcutsStatus.success,
              recents: [centaurus, faisalMosque],
            )
          : const PlaceShortcutsState(status: PlaceShortcutsStatus.success),
    );
    final bookingEmissions = StreamController<BookingState>();
    final rideEmissions = StreamController<RideOptionsState>();
    addTearDown(bookingEmissions.close);
    addTearDown(rideEmissions.close);
    whenListen(booking, bookingEmissions.stream, initialState: start);
    whenListen(rideOptions, rideEmissions.stream, initialState: rideState);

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
      size: size,
      textScale: textScale,
      wrap: (child) => MultiBlocProvider(
        providers: [
          BlocProvider<LocationBloc>.value(value: location),
          BlocProvider<NearbyDriversBloc>.value(value: nearby),
          BlocProvider<UserProfileBloc>.value(value: profile),
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<BookingBloc>.value(value: booking),
          BlocProvider<RideOptionsBloc>.value(value: rideOptions),
          BlocProvider<CheckoutBloc>(create: (_) => idleCheckout()),
          BlocProvider<PlaceShortcutsBloc>.value(value: placeShortcuts),
        ],
        child: child,
      ),
    );
    await tester.pumpAndSettle();
    return _Home(booking, rideOptions, bookingEmissions, rideEmissions);
  }

  Future<void> chooseTrip(
    WidgetTester tester,
    _Home home,
    Place dropoff,
  ) async {
    final trip = const BookingState(
      currentPosition: blueArea,
      pickup: _gps,
    ).copyWith(dropoff: dropoff);
    when(() => home.booking.state).thenReturn(trip);
    home.bookingEmissions.add(trip);
    await tester.pumpAndSettle();
  }

  MapCamera cameraOf(WidgetTester tester) =>
      tester.widget<FlutterMap>(find.byType(FlutterMap)).mapController!.camera;

  Offset screenOf(WidgetTester tester, Coordinates point) =>
      cameraOf(tester).latLngToScreenOffset(point.toLatLng());

  /// The free part of the map: below the top controls, above the sheet.
  (double, double) band(WidgetTester tester) => (
    tester.getRect(find.byType(RiderTopOverlay)).bottom,
    tester.getRect(find.byType(TripSheetHeader)).top,
  );

  void expectInBand(WidgetTester tester, Iterable<Coordinates> points) {
    final (top, bottom) = band(tester);
    final width = tester.view.physicalSize.width;
    for (final point in points) {
      final offset = screenOf(tester, point);
      expect(offset.dy, inInclusiveRange(top, bottom), reason: '$point');
      expect(offset.dx, inInclusiveRange(0, width), reason: '$point');
    }
  }

  for (final size in _sizes) {
    testWidgets('a 5 km trip is fitted into the free band at '
        '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      final home = await pumpHome(
        tester,
        size: size,
        rideState: RideOptionsState(
          status: RideOptionsStatus.success,
          quote: _farQuote,
        ),
      );

      await chooseTrip(tester, home, _farDropoff);

      expect(find.byType(RideOptionCard), findsOneWidget);
      final zoom = cameraOf(tester).zoom;
      expect(zoom, greaterThanOrEqualTo(12));
      expectInBand(tester, [blueArea, _farDropoff.coordinates]);
      // The full margins hold, so the minimum route share never kicked in.
      final (top, bottom) = band(tester);
      expect(
        screenOf(tester, _farDropoff.coordinates).dy - top,
        greaterThanOrEqualTo(AppSpacing.sm - 0.5),
      );
      expect(
        bottom - screenOf(tester, blueArea).dy,
        greaterThanOrEqualTo(AppSpacing.md - 0.5),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('expanding the sheet does not move the camera', (tester) async {
    final home = await pumpHome(
      tester,
      rideState: RideOptionsState(
        status: RideOptionsStatus.success,
        quote: _farQuote,
      ),
    );
    await chooseTrip(tester, home, _farDropoff);
    final before = cameraOf(tester);

    await tester.tap(find.byType(TripSheetHeader));
    await tester.pumpAndSettle();

    expect(find.byType(RideOptionCard), findsNWidgets(3));
    final after = cameraOf(tester);
    expect(after.zoom, before.zoom);
    expect(after.center, before.center);
  });

  testWidgets('without a trip the anchor sits in the free band', (
    tester,
  ) async {
    await pumpHome(tester);

    final top = tester.getRect(find.byType(RiderTopOverlay)).bottom;
    final sheetTop = tester.getTopLeft(find.byType(WhereToSheet)).dy;
    final anchor = screenOf(tester, blueArea);
    expect(anchor.dy, inInclusiveRange(top, sheetTop));
    final middle = (top + AppSpacing.sm + sheetTop - AppSpacing.md) / 2;
    expect((anchor.dy - middle).abs(), lessThan(1));
  });

  for (final shortcuts in const [true, false]) {
    testWidgets('choosing a drop-off fits both pins in the band '
        '${shortcuts ? 'with' : 'without'} shortcuts at 1.5 text', (
      tester,
    ) async {
      final home = await pumpHome(
        tester,
        textScale: 1.5,
        shortcuts: shortcuts,
      );

      await chooseTrip(tester, home, faisalMosque);

      expect(cameraOf(tester).zoom, greaterThanOrEqualTo(12));
      expectInBand(tester, [blueArea, faisalMosque.coordinates]);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a route that arrives is fitted into the band with its bend', (
    tester,
  ) async {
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
    final home = await pumpHome(
      tester,
      rideState: const RideOptionsState(status: RideOptionsStatus.loading),
    );
    await chooseTrip(tester, home, faisalMosque);

    final success = RideOptionsState(
      status: RideOptionsStatus.success,
      quote: quote,
    );
    when(() => home.rideOptions.state).thenReturn(success);
    home.rideEmissions.add(success);
    await tester.pumpAndSettle();

    expectInBand(tester, [blueArea, faisalMosque.coordinates, detour]);
    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('after a shrinking state, Back collapses once, then clears the '
      'trip', (tester) async {
    final home = await pumpHome(
      tester,
      rideState: const RideOptionsState(
        status: RideOptionsStatus.failure,
        failure: NetworkFailure(),
      ),
    );
    await chooseTrip(tester, home, _farDropoff);
    await tester.tap(find.byType(TripSheetHeader));
    await tester.pumpAndSettle();

    const loading = RideOptionsState(status: RideOptionsStatus.loading);
    when(() => home.rideOptions.state).thenReturn(loading);
    home.rideEmissions.add(loading);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TripSheetHeader));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    verify(() => home.booking.add(const BookingCleared())).called(1);
  });
}
