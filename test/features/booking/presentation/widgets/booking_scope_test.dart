import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/booking_scope.dart';

import '../../../../helpers/pump_localized.dart';
import '../../../ride/ride_fixtures.dart';
import '../../booking_fixtures.dart';

class _MockBooking extends MockBloc<BookingEvent, BookingState>
    implements BookingBloc {}

class _MockShortcuts extends MockBloc<PlaceShortcutsEvent, PlaceShortcutsState>
    implements PlaceShortcutsBloc {}

void main() {
  late _MockBooking booking;
  late MockRideOptionsBloc rideOptions;
  late StreamController<BookingState> emissions;
  late MockCheckoutBloc checkout;
  late StreamController<CheckoutState> checkoutEmissions;

  const here = Place(
    id: BookingBloc.currentPlaceId,
    name: '',
    address: '',
    coordinates: blueArea,
  );

  setUpAll(() {
    registerFallbackValue(
      const RideOptionsTripChanged(
        pickup: null,
        dropoff: null,
        pickupFollowsGps: true,
      ),
    );
    registerFallbackValue(const BookingCleared());
  });

  setUp(() async {
    await sl.reset();
    booking = _MockBooking();
    rideOptions = MockRideOptionsBloc();
    emissions = StreamController<BookingState>();
    whenListen(booking, emissions.stream, initialState: const BookingState());
    when(() => rideOptions.state).thenReturn(const RideOptionsState());
    checkout = MockCheckoutBloc();
    checkoutEmissions = StreamController<CheckoutState>();
    whenListen(
      checkout,
      checkoutEmissions.stream,
      initialState: const CheckoutState(),
    );
    final shortcuts = _MockShortcuts();
    when(() => shortcuts.state).thenReturn(const PlaceShortcutsState());
    sl
      ..registerFactory<BookingBloc>(() => booking)
      ..registerFactory<PlaceShortcutsBloc>(() => shortcuts)
      ..registerFactory<RideOptionsBloc>(() => rideOptions)
      ..registerFactory<CheckoutBloc>(() => checkout);
  });

  tearDown(() async {
    await emissions.close();
    await checkoutEmissions.close();
    await sl.reset();
  });

  Future<void> pump(WidgetTester tester) => tester.pumpLocalized(
    const BookingScope(child: Scaffold(body: Text('rider area'))),
  );

  testWidgets('a new drop-off tells the ride options about the trip', (
    tester,
  ) async {
    await pump(tester);

    emissions.add(const BookingState(pickup: here, dropoff: centaurus));
    await tester.pump();

    verify(
      () => rideOptions.add(
        const RideOptionsTripChanged(
          pickup: blueArea,
          dropoff: centaurusCoordinates,
          pickupFollowsGps: true,
        ),
      ),
    ).called(1);
  });

  testWidgets('a chosen pickup is not marked as following GPS', (
    tester,
  ) async {
    await pump(tester);

    emissions.add(
      const BookingState(
        pickup: faisalMosque,
        pickupSource: PickupSource.chosen,
        dropoff: centaurus,
      ),
    );
    await tester.pump();

    verify(
      () => rideOptions.add(
        const RideOptionsTripChanged(
          pickup: faisalMosqueCoordinates,
          dropoff: centaurusCoordinates,
          pickupFollowsGps: false,
        ),
      ),
    ).called(1);
  });

  testWidgets('a change that leaves the coordinates alone sends nothing', (
    tester,
  ) async {
    await pump(tester);
    emissions.add(const BookingState(pickup: here, dropoff: centaurus));
    await tester.pump();
    clearInteractions(rideOptions);

    emissions.add(
      BookingState(
        pickup: Place(
          id: here.id,
          name: 'Blue Area',
          address: '',
          coordinates: blueArea,
        ),
        dropoff: centaurus,
      ),
    );
    await tester.pump();

    verifyNever(() => rideOptions.add(any()));
  });

  group('checkout', () {
    Future<void> pumpRouted(WidgetTester tester) {
      final router = GoRouter(
        initialLocation: '/rider',
        routes: [
          ShellRoute(
            builder: (_, _, child) => BookingScope(child: child),
            routes: [
              GoRoute(
                path: '/rider',
                builder: (_, _) => const Scaffold(body: Text('rider home')),
                routes: [
                  GoRoute(
                    path: 'ride/:rideId',
                    builder: (_, state) => Scaffold(
                      body: Text('ride ${state.pathParameters['rideId']}'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      return tester.pumpLocalizedRouter(router);
    }

    testWidgets('a created ride opens the ride screen', (tester) async {
      await pumpRouted(tester);

      checkoutEmissions
        ..add(
          const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
        )
        ..add(
          CheckoutState(
            submitStatus: CheckoutSubmitStatus.success,
            requestedRide: sampleRide,
          ),
        );
      await tester.pumpAndSettle();

      expect(find.text('ride $sampleRideId'), findsOneWidget);
    });

    testWidgets('a created ride clears the trip and the submit state', (
      tester,
    ) async {
      await pumpRouted(tester);

      checkoutEmissions.add(
        CheckoutState(
          submitStatus: CheckoutSubmitStatus.success,
          requestedRide: sampleRide,
        ),
      );
      await tester.pumpAndSettle();

      verify(() => booking.add(const BookingCleared())).called(1);
      verify(() => checkout.add(const CheckoutReset())).called(1);
    });

    testWidgets('a failed request keeps the trip', (tester) async {
      await pumpRouted(tester);

      checkoutEmissions.add(
        const CheckoutState(
          submitStatus: CheckoutSubmitStatus.failure,
          failure: NetworkFailure(),
        ),
      );
      await tester.pump();
      await tester.pump();

      verifyNever(() => booking.add(any()));
      verifyNever(() => checkout.add(const CheckoutReset()));
    });

    testWidgets('a failed request shows its message', (tester) async {
      await pumpRouted(tester);

      checkoutEmissions
        ..add(
          const CheckoutState(submitStatus: CheckoutSubmitStatus.submitting),
        )
        ..add(
          const CheckoutState(
            submitStatus: CheckoutSubmitStatus.failure,
            failure: NetworkFailure(),
          ),
        );
      await tester.pump();
      await tester.pump();

      expect(
        find.text(
          'No internet connection. Check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('rider home'), findsOneWidget);
    });
  });
}
