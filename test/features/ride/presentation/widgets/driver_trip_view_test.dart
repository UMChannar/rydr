import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';
import 'package:rydr/features/ride/presentation/widgets/collect_cash_view.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_to_pickup_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_status_pill.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_loading_view.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../ride_fixtures.dart';
import '../driver_trip_test_helpers.dart';
import '../trip_actions_test_helpers.dart';

class _MockTracking extends MockBloc<DriverTrackingEvent, DriverTrackingState>
    implements DriverTrackingBloc {}

void main() {
  late MockDriverTripBloc trip;
  late MockTripActionsCubit actions;
  late _MockTracking tracking;

  setUpAll(() {
    registerFallbackValue(const DriverTripHeadingRequested());
    registerFallbackValue(
      const DriverTrackingApproachRequested(
        from: Coordinates(0, 0),
        to: Coordinates(0, 0),
      ),
    );
  });

  setUp(() async {
    tracking = _MockTracking();
    whenListen(
      tracking,
      const Stream<DriverTrackingState>.empty(),
      initialState: const DriverTrackingState(),
    );
    await sl.reset();
    sl.registerFactory<DriverTrackingBloc>(() => tracking);
  });

  tearDown(() => sl.reset());

  DriverTripState ready(RideStatus status, {DriverPayout? payout}) =>
      DriverTripState(
        status: RideViewStatus.success,
        ride: tripRide(status),
        payout: payout,
      );

  /// Opens the view over a home page, so back has somewhere to go.
  Future<void> pump(
    WidgetTester tester,
    DriverTripState state, {
    Stream<DriverTripState>? changes,
    Stream<TripActionsState>? actionStates,
    bool dark = false,
    double textScale = 1,
  }) async {
    trip = stubDriverTripBloc(state);
    if (changes != null) {
      whenListen(trip, changes, initialState: state);
    }
    actions = stubTripActionsCubit();
    if (actionStates != null) {
      whenListen(
        actions,
        actionStates,
        initialState: const TripActionsState(),
      );
    }
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/trip'),
              child: const Text('home'),
            ),
          ),
        ),
        GoRoute(
          path: '/trip',
          builder: (context, state) => withDriverTrip(
            trip,
            actions,
            DriverTripView(
              rideId: sampleRideId,
              tileProvider: FakeTileProvider(),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpLocalizedRouter(
      router,
      dark: dark,
      textScale: textScale,
    );
    await tester.tap(find.text('home'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.state<NavigatorState>(find.byType(Navigator).last).maybePop();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('loading shows the skeleton and back leaves', (tester) async {
    await pump(tester, const DriverTripState(status: RideViewStatus.loading));

    expect(find.byType(RideLoadingView), findsOneWidget);
    await pressBack(tester);
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('a failure shows the message and retry follows the ride again', (
    tester,
  ) async {
    await pump(
      tester,
      const DriverTripState(
        status: RideViewStatus.failure,
        failure: NetworkFailure(),
      ),
    );

    expect(find.byType(ErrorView), findsOneWidget);
    await tester.tap(find.text('Try again'));

    verify(
      () => trip.add(const DriverTripSubscriptionRequested(sampleRideId)),
    ).called(1);
  });

  testWidgets('a missing ride shows the empty state and leaves', (
    tester,
  ) async {
    await pump(tester, const DriverTripState(status: RideViewStatus.empty));

    expect(find.byType(EmptyView), findsOneWidget);
    expect(find.text('Ride not found'), findsOneWidget);
    await tester.tap(find.text('Back to home'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  for (final status in [
    RideStatus.requested,
    RideStatus.cancelledByDriver,
    RideStatus.noDriverFound,
  ]) {
    testWidgets('${status.name} shows the unavailable view and leaves', (
      tester,
    ) async {
      await pump(tester, ready(status));

      expect(find.byType(RideLoadingView), findsNothing);
      expect(find.byType(EmptyView), findsOneWidget);
      expect(find.text('This ride is no longer available.'), findsOneWidget);

      await pressBack(tester);
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('${status.name} has a Back to home button', (tester) async {
      await pump(tester, ready(status));

      await tester.tap(find.text('Back to home'));
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
    });
  }

  testWidgets('heading to the pickup shows the pill, the sheet and the car', (
    tester,
  ) async {
    await pump(tester, ready(RideStatus.driverArriving));

    expect(find.byType(DriverTripStatusPill), findsOneWidget);
    expect(find.text('Heading to pickup'), findsOneWidget);
    expect(find.byType(DriverToPickupSheet), findsOneWidget);
    final started =
        verify(() => tracking.add(captureAny())).captured.single
            as DriverTrackingStarted;
    expect(started.driverId, 'driver-1');
    expect(started.loadProfile, isFalse);
  });

  for (final (status, title) in [
    (RideStatus.driverArrived, 'At pickup · waiting for rider'),
    (RideStatus.inProgress, 'On trip'),
  ]) {
    testWidgets('${status.name} shows "$title"', (tester) async {
      await pump(tester, ready(status));

      expect(find.text(title), findsOneWidget);
    });
  }

  for (final status in [
    RideStatus.accepted,
    RideStatus.driverArriving,
    RideStatus.driverArrived,
    RideStatus.inProgress,
  ]) {
    testWidgets('back does nothing while ${status.name}', (tester) async {
      await pump(tester, ready(status));

      await pressBack(tester);

      expect(find.byType(DriverTripView), findsOneWidget);
      expect(find.text('home'), findsNothing);
    });
  }

  testWidgets('completed shows the cash screen and back does nothing', (
    tester,
  ) async {
    final payout = const DriverPayoutCalculator().split(52000);
    await pump(tester, ready(RideStatus.completed, payout: payout));

    expect(find.byType(CollectCashView), findsOneWidget);
    await pressBack(tester);
    expect(find.byType(CollectCashView), findsOneWidget);

    await tester.tap(find.text('Cash received'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('the rider cancelling shows a snackbar and leaves the trip', (
    tester,
  ) async {
    await pump(
      tester,
      ready(RideStatus.driverArriving),
      changes: Stream.value(ready(RideStatus.cancelledByRider)),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(DriverTripView), findsNothing);
    expect(find.text('home'), findsOneWidget);
    expect(find.text('The rider cancelled this trip'), findsOneWidget);
  });

  testWidgets('a failed command shows its message', (tester) async {
    await pump(
      tester,
      ready(RideStatus.driverArrived),
      changes: Stream.value(
        ready(RideStatus.driverArrived).copyWith(
          action: RideActionStatus.failure,
          actionFailure: const NetworkFailure(),
          actionFailureId: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(const NetworkFailure().message), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a failed set-off offers Retry that sets off again', (
    tester,
  ) async {
    await pump(
      tester,
      ready(RideStatus.accepted),
      changes: Stream.value(
        ready(RideStatus.accepted).copyWith(
          action: RideActionStatus.failure,
          actionFailure: const NetworkFailure(),
          actionFailureId: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text(const NetworkFailure().message), findsOneWidget);
    await tester.tap(find.widgetWithText(SnackBarAction, 'Retry'));

    verify(() => trip.add(const DriverTripHeadingRequested())).called(1);
  });

  testWidgets('a maps problem shows a snackbar', (tester) async {
    await pump(
      tester,
      ready(RideStatus.driverArriving),
      actionStates: Stream.value(
        const TripActionsState(
          problem: TripActionProblem.directions,
          noticeId: 1,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text("Couldn't open maps"), findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final status in [
      RideStatus.driverArriving,
      RideStatus.driverArrived,
      RideStatus.inProgress,
    ]) {
      testWidgets('${status.name} fits at 360 dp and 1.3 (dark: $dark)', (
        tester,
      ) async {
        await pump(tester, ready(status), dark: dark, textScale: 1.3);

        expect(tester.takeException(), isNull);
      });
    }
  }
}
