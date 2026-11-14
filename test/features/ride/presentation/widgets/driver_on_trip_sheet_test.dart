import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_on_trip_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/sos_button.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/pump_localized.dart';
import '../driver_trip_test_helpers.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  const progress = RouteProgress(
    fraction: 0.4,
    remainingMeters: 3800,
    remaining: Duration(minutes: 11),
  );
  late MockDriverTripBloc bloc;
  late MockTripActionsCubit actions;
  late FakeClock clock;

  setUp(() {
    registerFallbackValue(const TripCompletionConfirmed());
    bloc = stubDriverTripBloc(const DriverTripState());
    actions = stubTripActionsCubit();
    clock = FakeClock(tripStart.add(const Duration(minutes: 3, seconds: 42)));
  });

  Future<void> pump(
    WidgetTester tester, {
    RouteProgress? at = progress,
    RideStatus status = RideStatus.inProgress,
    bool submitting = false,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    withDriverTrip(
      bloc,
      actions,
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: DriverOnTripSheet(
            ride: tripRide(status),
            progress: at,
            submitting: submitting,
            maxHeight: 444,
            clock: clock,
          ),
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
  );

  testWidgets('shows the drop-off, what is left and the trip figures', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Dropping off'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('11 min · 3.8 km'), findsOneWidget);
    expect(find.byType(TripProgressBar), findsOneWidget);
    expect(find.text('Fare'), findsOneWidget);
    expect(find.text('Rs 520 · Cash'), findsOneWidget);
    expect(find.text('Elapsed'), findsOneWidget);
    expect(find.text('0:42'), findsOneWidget);
    expect(find.text('Ride type'), findsOneWidget);
    expect(find.text('Economy'), findsOneWidget);
  });

  testWidgets('without a position the remaining figures are left out', (
    tester,
  ) async {
    await pump(tester, at: null);

    expect(find.byType(TripProgressBar), findsNothing);
    expect(find.textContaining('km'), findsNothing);
    expect(find.text('Complete trip'), findsOneWidget);
  });

  testWidgets('Complete trip completes the trip', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Complete trip'));

    verify(() => bloc.add(const TripCompletionConfirmed())).called(1);
  });

  testWidgets('Complete trip does nothing while a command is sent', (
    tester,
  ) async {
    await pump(tester, submitting: true);

    await tester.tap(find.byType(FilledButton), warnIfMissed: false);

    verifyNever(() => bloc.add(any()));
  });

  testWidgets('SOS dials the emergency number', (tester) async {
    await pump(tester);

    expect(find.byType(SosButton), findsOneWidget);
    await tester.tap(find.byType(SosButton));

    verify(() => actions.callEmergency()).called(1);
  });

  testWidgets('the elapsed time counts up each second', (tester) async {
    await pump(tester);

    clock.advance(const Duration(seconds: 3));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('0:45'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('fits at 360 dp and text scale 1.3 (dark: $dark)', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text('Complete trip'), findsOneWidget);
      expect(
        tester.getSize(find.byType(SosButton)).height,
        greaterThanOrEqualTo(48),
      );
    });
  }
}
