import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/core/widgets/car_marker.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/vehicle.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_arrived_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_stack.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_view.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_in_progress_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_map.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

import 'package:rydr/features/ride/presentation/widgets/ride_status_banner.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';
import '../../ride_fixtures.dart';
import '../trip_actions_test_helpers.dart';

class _MockGetDriverProfile extends Mock implements GetDriverProfile {}

class _MockWatchDriverLocation extends Mock implements WatchDriverLocation {}

void main() {
  late _MockGetDriverProfile getProfile;
  late _MockWatchDriverLocation watchLocation;
  late MockGetRoute getRoute;
  late StreamController<Result<DriverLocation?>> locations;
  late MockTripActionsCubit actions;
  var cancelled = 0;

  final ride = Ride(
    id: sampleRideId,
    riderId: sampleRiderId,
    status: RideStatus.accepted,
    driverId: sampleDriverPublicProfile.id,
    pickup: sampleRide.pickup,
    dropoff: sampleRide.dropoff,
    rideType: sampleRide.rideType,
    route: sampleRide.route,
    fare: sampleRide.fare,
    paymentMethod: sampleRide.paymentMethod,
    requestedAt: sampleRide.requestedAt,
  );
  final driverLocation = DriverLocation(
    driverId: sampleDriverPublicProfile.id,
    rideType: ride.rideType,
    position: GeoMath.offset(ride.pickup.coordinates, 1000, 90),
    bearing: 90,
  );

  setUp(() async {
    await sl.reset();
    cancelled = 0;
    actions = stubTripActionsCubit();
    getProfile = _MockGetDriverProfile();
    watchLocation = _MockWatchDriverLocation();
    getRoute = getRouteFindingNone();
    locations = StreamController<Result<DriverLocation?>>.broadcast();
    when(() => getProfile(any())).thenAnswer(
      (_) async => const Ok<DriverPublicProfile?>(sampleDriverPublicProfile),
    );
    when(() => watchLocation(any())).thenAnswer((_) => locations.stream);
    sl.registerFactory(
      () => DriverTrackingBloc(
        getProfile,
        watchLocation,
        const PickupEtaEstimator(),
        getRoute,
      ),
    );
  });

  tearDown(() async {
    await locations.close();
    await sl.reset();
  });

  Future<void> pump(
    WidgetTester tester, {
    Ride? atRide,
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) async {
    await tester.pumpLocalized(
      withTripActions(
        actions,
        Scaffold(
          body: RideTripView(
            ride: atRide ?? ride,
            onCancel: () => cancelled++,
            tileProvider: FakeTileProvider(),
          ),
        ),
      ),
      dark: dark,
      textScale: textScale,
      size: size,
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('shows the driver name, rating, vehicle and plate', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Bilal Raza'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
    expect(find.text('Suzuki Cultus · White'), findsOneWidget);
    expect(find.text('ICT / AKD 305'), findsOneWidget);
    expect(find.bySemanticsLabel('Number plate ICT / AKD 305'), findsOneWidget);
    expect(find.bySemanticsLabel('Rated 4.9 out of 5'), findsOneWidget);
    expect(find.text('Driver is on the way'), findsOneWidget);
    expect(find.textContaining('Meet at'), findsOneWidget);
  });

  testWidgets('an unknown driver shows the fallback card and can cancel', (
    tester,
  ) async {
    when(
      () => getProfile(any()),
    ).thenAnswer((_) async => const Ok<DriverPublicProfile?>(null));
    await pump(tester);

    expect(find.text('Your driver'), findsOneWidget);
    expect(find.text('ICT / AKD 305'), findsNothing);
    await tester.tap(find.text('Cancel ride'));
    expect(cancelled, 1);
  });

  testWidgets('a failed lookup also shows the fallback card', (tester) async {
    when(
      () => getProfile(any()),
    ).thenAnswer((_) async => const Err<DriverPublicProfile?>(ServerFailure()));
    await pump(tester);

    expect(find.text('Your driver'), findsOneWidget);
  });

  testWidgets('shows a skeleton while the card loads', (tester) async {
    final pending = Completer<Result<DriverPublicProfile?>>();
    when(() => getProfile(any())).thenAnswer((_) => pending.future);
    await pump(tester);

    expect(find.bySemanticsLabel('Loading driver details'), findsOneWidget);
    expect(find.text('Your driver'), findsNothing);
    await tester.tap(find.text('Cancel ride'));
    expect(cancelled, 1);
    pending.complete(const Ok<DriverPublicProfile?>(null));
    await tester.pump();
  });

  testWidgets('a location puts the car on the map and shows the eta', (
    tester,
  ) async {
    await pump(tester);
    expect(find.byType(CarMarker), findsNothing);
    expect(find.text('min'), findsNothing);

    locations.add(Ok(driverLocation));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CarMarker), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('min'), findsOneWidget);
  });

  testWidgets('a location error says so and keeps the car', (tester) async {
    await pump(tester);
    locations.add(Ok(driverLocation));
    await tester.pump();
    locations.add(const Err(ServerFailure()));
    await tester.pump();
    await tester.pump();

    expect(find.text('Live location unavailable'), findsOneWidget);
    expect(find.byType(CarMarker), findsOneWidget);
    expect(find.text('min'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Arriving in')), findsNothing);
  });

  testWidgets('the recenter button has a tooltip', (tester) async {
    await pump(tester);

    expect(
      tester.getRect(find.byType(RideStatusBanner)).height,
      lessThan(150),
    );
    expect(find.byTooltip('Recenter map'), findsOneWidget);
    await tester.tap(find.byTooltip('Recenter map'));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the recenter button hides when the sheet leaves no room', (
    tester,
  ) async {
    await pump(tester, textScale: 1.3, size: const Size(360, 400));

    final fade = find.ancestor(
      of: find.byIcon(Icons.my_location),
      matching: find.byType(AnimatedOpacity),
    );
    expect(tester.widget<AnimatedOpacity>(fade).opacity, 0);
    final ignore = find.ancestor(
      of: find.byIcon(Icons.my_location),
      matching: find.byType(IgnorePointer),
    );
    expect(tester.widget<IgnorePointer>(ignore.first).ignoring, isTrue);
  });

  Ride withStatus(RideStatus status, {DateTime? arrivedAt}) => Ride(
    id: ride.id,
    riderId: ride.riderId,
    status: status,
    driverId: ride.driverId,
    pickup: ride.pickup,
    dropoff: ride.dropoff,
    rideType: ride.rideType,
    route: ride.route,
    fare: ride.fare,
    paymentMethod: ride.paymentMethod,
    requestedAt: ride.requestedAt,
    arrivedAt: arrivedAt,
  );

  final approach = TripRoute(
    distanceMeters: 1000,
    durationSeconds: 240,
    points: [driverLocation.position, ride.pickup.coordinates],
  );

  group('during the trip', () {
    final onRoute = DriverLocation(
      driverId: sampleDriverPublicProfile.id,
      rideType: ride.rideType,
      position: ride.route.points[1],
      bearing: 0,
    );

    testWidgets('shows the drop-off, minutes and progress from the position', (
      tester,
    ) async {
      await pump(tester, atRide: withStatus(RideStatus.inProgress));
      expect(find.text('Arriving at Faisal Mosque'), findsOneWidget);
      expect(find.byType(TripProgressBar), findsNothing);

      locations.add(Ok(onRoute));
      await tester.pump();
      await tester.pump();

      expect(find.text('Trip in progress'), findsOneWidget);
      expect(find.byType(TripProgressBar), findsOneWidget);
      expect(find.text('min'), findsOneWidget);
      expect(find.textContaining('ETA '), findsOneWidget);
      expect(find.byType(CarMarker), findsOneWidget);
      expect(find.byType(PolylineLayer), findsOneWidget);
    });

    testWidgets('a lost position hides the estimate and keeps the car', (
      tester,
    ) async {
      await pump(tester, atRide: withStatus(RideStatus.inProgress));
      locations.add(Ok(onRoute));
      await tester.pump();
      locations.add(const Err(ServerFailure()));
      await tester.pump();
      await tester.pump();

      expect(find.text('Live location unavailable'), findsOneWidget);
      expect(find.byType(CarMarker), findsOneWidget);
      expect(find.byType(TripProgressBar), findsNothing);
      expect(find.text('min'), findsNothing);
      expect(find.textContaining('ETA '), findsNothing);
      expect(find.text('Arriving at Faisal Mosque'), findsOneWidget);
    });

    testWidgets('completed shows the fare sheet and the banner', (
      tester,
    ) async {
      await pump(tester, atRide: withStatus(RideStatus.completed));

      expect(find.text('Trip completed'), findsOneWidget);
      expect(find.text("You've arrived"), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);
      expect(find.byType(TripProgressBar), findsNothing);
    });

    for (final status in [RideStatus.inProgress, RideStatus.completed]) {
      for (final dark in [false, true]) {
        testWidgets('$status has no overflow at 360dp, 1.3 text, dark=$dark', (
          tester,
        ) async {
          await pump(
            tester,
            atRide: withStatus(status),
            dark: dark,
            textScale: 1.3,
          );
          locations.add(Ok(onRoute));
          await tester.pump();
          await tester.pump();

          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('draws the approach road while the driver is on the way', (
    tester,
  ) async {
    when(
      () => getRoute(any()),
    ).thenAnswer((_) async => Ok<TripRoute?>(approach));
    await pump(tester, atRide: withStatus(RideStatus.driverArriving));
    expect(find.byType(PolylineLayer), findsOneWidget);

    locations.add(Ok(driverLocation));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byType(PolylineLayer), findsNWidgets(2));
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('the camera fits to the sheet and banner of the new phase', (
    tester,
  ) async {
    final fits = <EdgeInsets>[];
    TripMap.fitObserver = fits.add;
    addTearDown(() => TripMap.fitObserver = null);
    await pump(tester, atRide: withStatus(RideStatus.driverArrived));
    await tester.pump();
    final arrivedSheet = tester.getSize(find.byType(DriverArrivedSheet)).height;

    await pump(tester, atRide: withStatus(RideStatus.inProgress));
    await tester.pump();
    await tester.pump();

    final sheet = tester.getSize(find.byType(TripInProgressSheet)).height;
    final banner = tester.getRect(find.byType(RideStatusBanner));
    expect(sheet, isNot(closeTo(arrivedSheet, 8)));
    expect(
      fits.last.bottom,
      closeTo(sheet + AppSpacing.lg + AppSizes.carMarkerHitBox / 2, 8),
    );
    expect(
      fits.last.top,
      closeTo(banner.bottom + AppSpacing.sm + LocationPin.height, 8),
    );
  });

  testWidgets('at the pickup the arrived banner and sheet replace the rest', (
    tester,
  ) async {
    when(
      () => getRoute(any()),
    ).thenAnswer((_) async => Ok<TripRoute?>(approach));
    await pump(
      tester,
      atRide: withStatus(
        RideStatus.driverArrived,
        arrivedAt: DateTime.now().toUtc(),
      ),
    );
    locations.add(
      Ok(
        DriverLocation(
          driverId: driverLocation.driverId,
          rideType: ride.rideType,
          position: ride.pickup.coordinates,
          bearing: 0,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Bilal Raza has arrived'), findsOneWidget);
    expect(find.text('Look for a white Cultus'), findsOneWidget);
    expect(find.text('MATCH THIS PLATE'), findsOneWidget);
    expect(find.text('ICT / AKD 305'), findsOneWidget);
    expect(find.text('Free waiting time'), findsOneWidget);
    expect(find.text('Meet at Centaurus Mall'), findsNothing);
    expect(find.byType(CarMarker), findsOneWidget);
    expect(find.byType(PolylineLayer), findsOneWidget);
    expect(find.text('min'), findsNothing);

    await tester.tap(find.text('Cancel ride · Rs 100 fee applies'));
    expect(cancelled, 1);
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('arrived without an arrival time hides the countdown', (
    tester,
  ) async {
    await pump(tester, atRide: withStatus(RideStatus.driverArrived));

    expect(find.text('Free waiting time'), findsNothing);
    expect(find.text('MATCH THIS PLATE'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp, 1.3 text, dark=$dark', (tester) async {
      await pump(tester, dark: dark, textScale: 1.3);
      locations.add(Ok(driverLocation));
      await tester.pump();
      await tester.pump();

      expect(find.text('Bilal Raza'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  group('trip actions', () {
    testWidgets('Call dials the driver and Share sends the trip text', (
      tester,
    ) async {
      await pump(tester);

      await tester.tap(find.text('Call'));
      await tester.tap(find.text('Share trip'));
      await tester.pump();

      verify(() => actions.callDriver('+920000000000')).called(1);
      verify(
        () => actions.share(
          "I'm on a Rydr trip with Bilal Raza in a Suzuki Cultus "
          '(ICT / AKD 305) from Centaurus Mall to Faisal Mosque.',
        ),
      ).called(1);
    });

    testWidgets('Call is disabled when the driver has no phone', (
      tester,
    ) async {
      when(() => getProfile(any())).thenAnswer(
        (_) async => const Ok<DriverPublicProfile?>(
          DriverPublicProfile(
            id: 'sim-driver-2',
            name: 'Bilal Raza',
            rideType: RideType.economy,
            vehicle: Vehicle(
              make: 'Suzuki',
              model: 'Cultus',
              color: VehicleColor.white,
              plate: 'ICT / AKD 305',
            ),
          ),
        ),
      );
      await pump(tester);

      expect(find.byTooltip('Phone number unavailable'), findsOneWidget);
      await tester.tap(find.text('Call'));
      verifyNever(() => actions.callDriver(any()));
    });

    testWidgets('Call is disabled while the driver card is unavailable', (
      tester,
    ) async {
      when(
        () => getProfile(any()),
      ).thenAnswer((_) async => const Ok<DriverPublicProfile?>(null));
      await pump(tester);

      expect(find.byTooltip('Phone number unavailable'), findsOneWidget);
      expect(find.text('Share trip'), findsOneWidget);
    });

    testWidgets('SOS shows only during the trip and dials emergency', (
      tester,
    ) async {
      for (final status in [
        RideStatus.accepted,
        RideStatus.driverArriving,
        RideStatus.driverArrived,
        RideStatus.completed,
      ]) {
        await pump(tester, atRide: withStatus(status));
        expect(find.text('SOS'), findsNothing, reason: '$status');
      }

      await pump(tester, atRide: withStatus(RideStatus.inProgress));
      expect(find.text('SOS'), findsOneWidget);
      await tester.tap(find.text('SOS'));
      verify(() => actions.callEmergency()).called(1);
    });

    testWidgets('the trip sheet offers Share live trip', (tester) async {
      await pump(tester, atRide: withStatus(RideStatus.inProgress));

      await tester.tap(find.text('Share live trip'));

      verify(() => actions.share(any())).called(1);
    });

    testWidgets('the arrived sheet has Call and Message but no Share', (
      tester,
    ) async {
      await pump(tester, atRide: withStatus(RideStatus.driverArrived));

      expect(find.text('Call'), findsOneWidget);
      expect(find.text('Message'), findsOneWidget);
      expect(find.text('Share trip'), findsNothing);
    });

    for (final (problem, message) in [
      (TripActionProblem.call, "Couldn't open the phone app"),
      (TripActionProblem.share, "Couldn't open sharing"),
      (TripActionProblem.directions, "Couldn't open maps"),
    ]) {
      testWidgets('a $problem problem shows its snackbar, again on repeat', (
        tester,
      ) async {
        final states = StreamController<TripActionsState>();
        addTearDown(states.close);
        whenListen(
          actions,
          states.stream,
          initialState: const TripActionsState(),
        );
        await pump(tester);
        expect(find.text(message), findsNothing);

        states.add(TripActionsState(problem: problem, noticeId: 1));
        await tester.pump();
        await tester.pump();
        expect(find.text(message), findsOneWidget);

        ScaffoldMessenger.of(
          tester.element(find.byType(RideTripStack)),
        ).clearSnackBars();
        await tester.pump();
        expect(find.text(message), findsNothing);

        states.add(TripActionsState(problem: problem, noticeId: 2));
        await tester.pump();
        await tester.pump();
        expect(find.text(message), findsOneWidget);
      });
    }

    testWidgets('a state without a new problem shows nothing', (tester) async {
      final states = StreamController<TripActionsState>();
      addTearDown(states.close);
      whenListen(
        actions,
        states.stream,
        initialState: const TripActionsState(),
      );
      await pump(tester);

      states.add(const TripActionsState());
      await tester.pump();

      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
