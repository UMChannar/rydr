import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/domain/usecases/cancel_ride.dart';
import 'package:rydr/features/ride/domain/usecases/expire_ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/pages/ride_page.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_view.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../trip_actions_test_helpers.dart';
import '../../../profile/profile_fixtures.dart';
import '../../ride_fixtures.dart';

class _MockWatchRide extends Mock implements WatchRide {}

class _MockCancelRide extends Mock implements CancelRide {}

class _MockExpireRideRequest extends Mock implements ExpireRideRequest {}

class _MockRequestRide extends Mock implements RequestRide {}

class _MockClock extends Mock implements Clock {}

class _MockGetDriverProfile extends Mock implements GetDriverProfile {}

class _MockWatchDriverLocation extends Mock implements WatchDriverLocation {}

void main() {
  late _MockWatchRide watchRide;
  late StreamController<Result<Ride?>> rides;
  late _MockCancelRide cancelRide;
  late _MockExpireRideRequest expire;
  late _MockRequestRide requestRide;
  late _MockClock clock;
  late _MockGetDriverProfile getDriverProfile;
  setUpAll(() {
    registerFallbackValue(
      const CancelRideParams(rideId: sampleRideId, reason: CancelReason.other),
    );
    registerFallbackValue(sampleRequest);
  });

  setUp(() async {
    await sl.reset();
    watchRide = _MockWatchRide();
    rides = StreamController<Result<Ride?>>.broadcast();
    when(() => watchRide(sampleRideId)).thenAnswer((_) => rides.stream);
    cancelRide = _MockCancelRide();
    expire = _MockExpireRideRequest();
    requestRide = _MockRequestRide();
    clock = _MockClock();
    when(() => clock.now()).thenReturn(sampleRide.requestedAt);
    sl.registerFactory(
      () => RideBloc(watchRide, cancelRide, expire, requestRide, clock),
    );
    sl.registerFactory<TripActionsCubit>(stubTripActionsCubit);
    getDriverProfile = _MockGetDriverProfile();
    final watchDriverLocation = _MockWatchDriverLocation();
    when(() => getDriverProfile(any())).thenAnswer(
      (_) async => const Ok<DriverPublicProfile?>(sampleDriverPublicProfile),
    );
    when(
      () => watchDriverLocation(any()),
    ).thenAnswer((_) => const Stream<Result<DriverLocation?>>.empty());
    sl.registerFactory(
      () => DriverTrackingBloc(
        getDriverProfile,
        watchDriverLocation,
        const PickupEtaEstimator(),
        getRouteFindingNone(),
      ),
    );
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
      RidePage(rideId: sampleRideId, tileProvider: FakeTileProvider()),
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
    expect(find.text('Finding your driver'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('Economy'), findsOneWidget);
    expect(find.text('Rs 520'), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
  });

  testWidgets('cancel button opens sheet and needs a selected reason', (
    tester,
  ) async {
    await pump(tester);
    await deliver(tester, Ok(sampleRide));
    await tester.ensureVisible(find.text('Cancel request'));
    await tester.tap(find.text('Cancel request'));
    await tester.pump(const Duration(milliseconds: 400));
    final confirm = find.widgetWithText(OutlinedButton, 'Cancel ride');
    expect(tester.widget<OutlinedButton>(confirm).onPressed, isNull);
    expect(
      find.text("No fee. Your driver hasn't arrived yet."),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('My plans changed'));
    await tester.tap(find.text('My plans changed'));
    await tester.pump();
    expect(tester.widget<OutlinedButton>(confirm).onPressed, isNotNull);
    when(() => cancelRide(any())).thenAnswer((_) async => Ok(sampleRide));
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pump(const Duration(milliseconds: 400));
    verify(
      () => cancelRide(
        const CancelRideParams(
          rideId: sampleRideId,
          reason: CancelReason.plansChanged,
        ),
      ),
    ).called(1);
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

    expect(find.text('Finding your driver'), findsOneWidget);
    verify(() => watchRide(sampleRideId)).called(2);
  });

  final accepted = Ride(
    id: sampleRideId,
    riderId: sampleRiderId,
    status: RideStatus.accepted,
    driverId: 'driver-1',
    pickup: sampleRide.pickup,
    dropoff: sampleRide.dropoff,
    rideType: sampleRide.rideType,
    route: sampleRide.route,
    fare: sampleRide.fare,
    paymentMethod: sampleRide.paymentMethod,
    requestedAt: sampleRide.requestedAt,
  );

  testWidgets('an accepted ride shows the driver card and can cancel', (
    tester,
  ) async {
    await pump(tester);
    await deliver(tester, Ok(accepted));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RideTripView), findsOneWidget);
    expect(find.text('Bilal Raza'), findsOneWidget);
    expect(find.text('Finding your driver'), findsNothing);
    await tester.tap(find.text('Cancel ride'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cancel this ride?'), findsOneWidget);
    expect(
      find.text("No fee. Your driver hasn't arrived yet."),
      findsOneWidget,
    );
  });

  testWidgets('the tracking survives accepted to driver arriving', (
    tester,
  ) async {
    await pump(tester);
    await deliver(tester, Ok(accepted));
    await tester.pump(const Duration(milliseconds: 400));
    final arriving = Ride(
      id: accepted.id,
      riderId: accepted.riderId,
      status: RideStatus.driverArriving,
      driverId: accepted.driverId,
      pickup: accepted.pickup,
      dropoff: accepted.dropoff,
      rideType: accepted.rideType,
      route: accepted.route,
      fare: accepted.fare,
      paymentMethod: accepted.paymentMethod,
      requestedAt: accepted.requestedAt,
    );

    await deliver(tester, Ok(arriving));

    expect(find.text('Bilal Raza'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading driver details'), findsNothing);
    verify(() => getDriverProfile(any())).called(1);
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cancel this ride?'), findsOneWidget);
  });

  testWidgets('system back opens cancellation while accepted', (tester) async {
    await pump(tester);
    await deliver(tester, Ok(accepted));

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Cancel this ride?'), findsOneWidget);
  });

  for (final (status, fee) in [
    (RideStatus.driverArriving, false),
    (RideStatus.driverArrived, true),
  ]) {
    testWidgets('system back opens cancellation at $status', (tester) async {
      await pump(tester);
      await deliver(
        tester,
        Ok(
          Ride(
            id: accepted.id,
            riderId: accepted.riderId,
            status: status,
            driverId: accepted.driverId,
            pickup: accepted.pickup,
            dropoff: accepted.dropoff,
            rideType: accepted.rideType,
            route: accepted.route,
            fare: accepted.fare,
            paymentMethod: accepted.paymentMethod,
            requestedAt: accepted.requestedAt,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Cancel this ride?'), findsOneWidget);
      expect(
        find.textContaining('A cancellation fee of'),
        fee ? findsOneWidget : findsNothing,
      );
      expect(
        find.text("No fee. Your driver hasn't arrived yet."),
        fee ? findsNothing : findsOneWidget,
      );
    });
  }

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
                builder: (_, state) => RidePage(
                  rideId: state.pathParameters['rideId']!,
                  tileProvider: FakeTileProvider(),
                ),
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

    testWidgets('system back opens cancellation while requested', (
      tester,
    ) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(sampleRide));

      await tester.binding.handlePopRoute();
      // The progress bar animates forever, so pumpAndSettle would not return.
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Finding your driver'), findsOneWidget);
      expect(find.text('rider home'), findsNothing);
      expect(find.text('Cancel this ride?'), findsOneWidget);
    });

    for (final status in [RideStatus.noDriverFound, RideStatus.accepted]) {
      testWidgets('status $status dismisses an open cancellation sheet', (
        tester,
      ) async {
        await pumpOverHome(tester);
        await deliver(tester, Ok(sampleRide));
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.ensureVisible(find.text('My plans changed'));
        await tester.tap(find.text('My plans changed'));
        await tester.pump();

        await deliver(
          tester,
          Ok(
            Ride(
              id: sampleRide.id,
              riderId: sampleRide.riderId,
              status: status,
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
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.text('Cancel this ride?'), findsNothing);
        expect(find.text('Your ride'), findsOneWidget);
        expect(find.text('rider home'), findsNothing);
        expect(router.canPop(), isTrue);
        if (status == RideStatus.noDriverFound) {
          expect(find.text('No drivers available'), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('rider home'), findsOneWidget);
        }
        verifyNever(() => cancelRide(any()));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
      'keeping a ride dismisses only the sheet and allows reopening',
      (
        tester,
      ) async {
        await pumpOverHome(tester);
        await deliver(tester, Ok(sampleRide));
        for (var attempt = 0; attempt < 2; attempt++) {
          await tester.binding.handlePopRoute();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.text('Cancel this ride?'), findsOneWidget);
          await tester.ensureVisible(find.text('Keep my ride'));
          await tester.tap(find.text('Keep my ride'));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
          expect(find.text('Cancel this ride?'), findsNothing);
          expect(find.text('Finding your driver'), findsOneWidget);
          expect(find.text('rider home'), findsNothing);
        }
        verifyNever(() => cancelRide(any()));
      },
    );

    testWidgets('retry follows the new ride id', (tester) async {
      await pumpOverHome(tester);
      final noDriver = Ride(
        id: sampleRide.id,
        riderId: sampleRide.riderId,
        status: RideStatus.noDriverFound,
        pickup: sampleRide.pickup,
        dropoff: sampleRide.dropoff,
        rideType: sampleRide.rideType,
        route: sampleRide.route,
        fare: sampleRide.fare,
        paymentMethod: sampleRide.paymentMethod,
        requestedAt: sampleRide.requestedAt,
      );
      final retried = Ride(
        id: 'new-id',
        riderId: sampleRide.riderId,
        status: RideStatus.requested,
        pickup: sampleRide.pickup,
        dropoff: sampleRide.dropoff,
        rideType: sampleRide.rideType,
        route: sampleRide.route,
        fare: sampleRide.fare,
        paymentMethod: sampleRide.paymentMethod,
        requestedAt: sampleRide.requestedAt,
      );
      await deliver(tester, Ok(noDriver));
      final pending = Completer<Result<Ride>>();
      when(() => requestRide(any())).thenAnswer((_) => pending.future);
      when(() => watchRide('new-id'))
          .thenAnswer((_) => Stream.value(Ok(retried)));
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      pending.complete(Ok(retried));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      verify(() => watchRide('new-id')).called(1);
      expect(
        router.routeInformationProvider.value.uri.path,
        '/rider/ride/new-id',
      );
      expect(find.text('Finding your driver'), findsOneWidget);
    });

    testWidgets('cancelled ride navigates home with feedback', (tester) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(sampleRide));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Cancel this ride?'), findsOneWidget);
      await deliver(
        tester,
        Ok(
          Ride(
            id: sampleRide.id,
            riderId: sampleRide.riderId,
            status: RideStatus.cancelledByRider,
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
      await tester.pumpAndSettle();
      expect(find.text('rider home'), findsOneWidget);
      expect(find.text('Ride cancelled'), findsOneWidget);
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

      expect(find.text('No drivers available'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('rider home'), findsOneWidget);
    });

    Ride at(RideStatus status, {PaymentMethod? payment}) => Ride(
      id: sampleRideId,
      riderId: sampleRiderId,
      status: status,
      driverId: 'driver-1',
      pickup: sampleRide.pickup,
      dropoff: sampleRide.dropoff,
      rideType: sampleRide.rideType,
      route: sampleRide.route,
      fare: sampleRide.fare,
      paymentMethod: payment ?? sampleRide.paymentMethod,
      requestedAt: sampleRide.requestedAt,
    );

    testWidgets('back is blocked and offers no cancel during the trip', (
      tester,
    ) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(at(RideStatus.inProgress)));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Trip in progress'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      expect(find.text('Cancel ride'), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Cancel this ride?'), findsNothing);
      expect(find.text('Trip in progress'), findsOneWidget);
      expect(find.text('rider home'), findsNothing);
      verifyNever(() => cancelRide(any()));
    });

    testWidgets('back works once the trip is completed', (tester) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(at(RideStatus.inProgress)));
      await deliver(tester, Ok(at(RideStatus.completed)));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Trip completed'), findsOneWidget);
      expect(find.byType(BackButton), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('rider home'), findsOneWidget);
    });

    testWidgets('Done on the completed sheet goes home', (tester) async {
      await pumpOverHome(tester);
      await deliver(tester, Ok(at(RideStatus.completed)));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text("You've arrived"), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      expect(find.text('rider home'), findsOneWidget);
      expect(find.text("You've arrived"), findsNothing);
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

      expect(find.text('Finding your driver'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
    testWidgets('accepted view has no overflow at 360dp, 1.3, dark=$dark', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);
      await deliver(tester, Ok(accepted));

      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Bilal Raza'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
