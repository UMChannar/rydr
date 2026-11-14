import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_to_pickup_sheet.dart';

import '../../../../helpers/pump_localized.dart';
import '../../ride_fixtures.dart';
import '../driver_trip_test_helpers.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  const toPickup = RouteProgress(
    fraction: 0.2,
    remainingMeters: 2400,
    remaining: Duration(minutes: 6),
  );
  late MockDriverTripBloc bloc;
  late MockTripActionsCubit actions;

  setUp(() {
    registerFallbackValue(const DriverArrivalConfirmed());
    bloc = stubDriverTripBloc(const DriverTripState());
    actions = stubTripActionsCubit();
  });

  Future<void> pump(
    WidgetTester tester, {
    RideStatus status = RideStatus.driverArriving,
    RouteProgress? progress = toPickup,
    bool submitting = false,
    bool headingFailed = false,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    withDriverTrip(
      bloc,
      actions,
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: DriverToPickupSheet(
            ride: tripRide(status),
            toPickup: progress,
            submitting: submitting,
            headingFailed: headingFailed,
            maxHeight: 444,
          ),
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
  );

  FilledButton arrived(WidgetTester tester) => tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, "I've arrived"),
  );

  testWidgets('shows the time and distance left and the pickup', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Picking up'), findsOneWidget);
    expect(find.text('6 min · 2.4 km'), findsOneWidget);
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('Jinnah Avenue, F-8/4'), findsOneWidget);
  });

  testWidgets('without a position the time and distance are left out', (
    tester,
  ) async {
    await pump(tester, progress: null);

    expect(find.textContaining('km'), findsNothing);
    expect(find.text('Centaurus Mall'), findsOneWidget);
  });

  testWidgets('Open in Google Maps asks for directions to the pickup', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Open in Google Maps'));

    verify(
      () => actions.openDirections(sampleRide.pickup.coordinates),
    ).called(1);
  });

  testWidgets("I've arrived confirms the arrival", (tester) async {
    await pump(tester);

    expect(arrived(tester).onPressed, isNotNull);
    await tester.tap(find.text("I've arrived"));

    verify(() => bloc.add(const DriverArrivalConfirmed())).called(1);
  });

  testWidgets("I've arrived is disabled until the driver is on the way", (
    tester,
  ) async {
    await pump(tester, status: RideStatus.accepted);

    expect(arrived(tester).onPressed, isNull);
    await tester.tap(find.text("I've arrived"), warnIfMissed: false);
    verifyNever(() => bloc.add(any()));
  });

  testWidgets('a failed set-off shows Retry instead of I\'ve arrived', (
    tester,
  ) async {
    await pump(tester, status: RideStatus.accepted, headingFailed: true);

    expect(find.text("I've arrived"), findsNothing);
    await tester.tap(find.text('Retry'));

    verify(() => bloc.add(const DriverTripHeadingRequested())).called(1);
  });

  testWidgets("I've arrived does nothing while a command is sent", (
    tester,
  ) async {
    await pump(tester, submitting: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton), warnIfMissed: false);
    verifyNever(() => bloc.add(any()));
    expect(bloc.state.action, RideActionStatus.idle);
  });

  for (final dark in [false, true]) {
    testWidgets('fits at 360 dp and text scale 1.3 (dark: $dark)', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text("I've arrived"), findsOneWidget);
    });
  }
}
