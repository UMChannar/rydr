import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/pages/ride_page.dart';

import '../../../../helpers/pump_localized.dart';
import '../../ride_fixtures.dart';

class _MockWatchRide extends Mock implements WatchRide {}

void main() {
  late _MockWatchRide watchRide;
  late StreamController<Result<Ride?>> rides;

  setUp(() async {
    await sl.reset();
    watchRide = _MockWatchRide();
    rides = StreamController<Result<Ride?>>.broadcast();
    when(() => watchRide(sampleRideId)).thenAnswer((_) => rides.stream);
    sl.registerFactory(() => RideBloc(watchRide));
  });

  tearDown(() async {
    await rides.close();
    await sl.reset();
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) async {
    await tester.pumpLocalized(
      const RidePage(rideId: sampleRideId),
      dark: dark,
      textScale: textScale,
    );
    await tester.pump();
  }

  /// Sends [result] down the ride stream and lets the bloc and UI catch up.
  Future<void> deliver(WidgetTester tester, Result<Ride?> result) async {
    rides.add(result);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows a skeleton until the ride arrives', (tester) async {
    await pump(tester);

    expect(find.bySemanticsLabel('Loading your ride'), findsOneWidget);
  });

  testWidgets('a requested ride shows the trip, ride type, fare and payment', (
    tester,
  ) async {
    await pump(tester);
    await deliver(tester, Ok(sampleRide));

    expect(find.text('Your ride'), findsOneWidget);
    expect(find.bySemanticsLabel('Searching for a driver'), findsOneWidget);
    expect(find.text('Looking for a driver'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('Rs 520'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
  });

  testWidgets('a card ride shows the card', (tester) async {
    await pump(tester);
    await deliver(
      tester,
      Ok(
        Ride(
          id: sampleRideId,
          riderId: sampleRiderId,
          status: RideStatus.requested,
          pickup: sampleRide.pickup,
          dropoff: sampleRide.dropoff,
          rideType: sampleRide.rideType,
          route: sampleRide.route,
          fare: sampleRide.fare,
          paymentMethod: const CardPayment(brand: 'Visa', last4: '4242'),
          requestedAt: sampleRide.requestedAt,
        ),
      ),
    );

    expect(find.text('Visa •••• 4242'), findsOneWidget);
  });

  testWidgets('an unknown ride says so', (tester) async {
    await pump(tester);
    await deliver(tester, const Ok(null));

    expect(find.text('Ride not found'), findsOneWidget);
    expect(find.text('Back to home'), findsOneWidget);
  });

  testWidgets('an error shows the message and retry subscribes again', (
    tester,
  ) async {
    await pump(tester);
    await deliver(tester, const Err(NetworkFailure()));

    expect(
      find.text('No internet connection. Check your connection and try again.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await deliver(tester, Ok(sampleRide));

    expect(find.text('Looking for a driver'), findsOneWidget);
    verify(() => watchRide(sampleRideId)).called(2);
  });

  group('leaving the ride screen', () {
    late GoRouter router;

    /// Home at `/rider` with the ride screen pushed over it, as BookingScope
    /// opens it.
    Future<void> pumpOverHome(WidgetTester tester) async {
      router = GoRouter(
        initialLocation: '/rider',
        routes: [
          GoRoute(
            path: '/rider',
            builder: (_, _) => const Scaffold(body: Text('rider home')),
            routes: [
              GoRoute(
                path: 'ride/:rideId',
                builder: (_, state) =>
                    RidePage(rideId: state.pathParameters['rideId']!),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpLocalizedRouter(router);
      unawaited(router.push('/rider/ride/$sampleRideId'));
      await tester.pumpAndSettle();
    }

    testWidgets('system back is ignored while the ride is requested', (
      tester,
    ) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(sampleRide));

      await tester.binding.handlePopRoute();
      // The progress bar animates forever, so pumpAndSettle would not return.
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Looking for a driver'), findsOneWidget);
      expect(find.text('rider home'), findsNothing);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('back works once the ride is over', (tester) async {
      await pumpOverHome(tester);
      await deliver(
        tester,
        Ok(
          Ride(
            id: sampleRideId,
            riderId: sampleRiderId,
            status: RideStatus.noDriverFound,
            pickup: sampleRide.pickup,
            dropoff: sampleRide.dropoff,
            rideType: sampleRide.rideType,
            route: sampleRide.route,
            fare: sampleRide.fare,
            paymentMethod: sampleRide.paymentMethod,
            requestedAt: sampleRide.requestedAt,
          ),
        ),
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('rider home'), findsOneWidget);
    });

    testWidgets('Back to home on an unknown ride goes home', (tester) async {
      await pumpOverHome(tester);
      await deliver(tester, const Ok(null));

      await tester.tap(find.text('Back to home'));
      await tester.pumpAndSettle();

      expect(find.text('rider home'), findsOneWidget);
      expect(find.text('Ride not found'), findsNothing);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp and 1.3 text scale, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);
      await deliver(tester, Ok(sampleRide));

      expect(find.text('Looking for a driver'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
