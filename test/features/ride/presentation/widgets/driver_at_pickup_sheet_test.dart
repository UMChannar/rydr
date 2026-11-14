import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/widgets/slide_to_confirm.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_at_pickup_sheet.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/pump_localized.dart';
import '../driver_trip_test_helpers.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  late MockDriverTripBloc bloc;
  late FakeClock clock;

  setUp(() {
    registerFallbackValue(const TripStartConfirmed());
    bloc = stubDriverTripBloc(const DriverTripState());
    clock = FakeClock(tripStart.add(const Duration(minutes: 1, seconds: 5)));
  });

  Future<void> pump(
    WidgetTester tester, {
    RideStatus status = RideStatus.driverArrived,
    bool submitting = false,
    bool dark = false,
    double textScale = 1,
  }) => tester.pumpLocalized(
    withDriverTrip(
      bloc,
      stubTripActionsCubit(),
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: DriverAtPickupSheet(
            ride: tripRide(status),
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

  Future<void> slide(WidgetTester tester, double fraction) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.chevron_right)),
    );
    await gesture.moveBy(Offset(240 * fraction, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('shows the wait, the trip and the slider', (tester) async {
    await pump(tester);

    expect(find.text('Elapsed'), findsOneWidget);
    expect(find.text('1:05'), findsOneWidget);
    expect(find.text('Faisal Mosque'), findsOneWidget);
    expect(find.text('6.4 km · 18 min'), findsOneWidget);
    expect(find.text('Rs 520 · Cash'), findsOneWidget);
    expect(find.text('Confirm the rider before starting'), findsOneWidget);
    expect(find.text('Slide to start trip'), findsOneWidget);
  });

  testWidgets('sliding all the way starts the trip', (tester) async {
    await pump(tester);

    await slide(tester, 1);

    verify(() => bloc.add(const TripStartConfirmed())).called(1);
  });

  testWidgets('a short slide does not start the trip', (tester) async {
    await pump(tester);

    await slide(tester, 0.4);

    verifyNever(() => bloc.add(any()));
  });

  testWidgets('the slider is off while a command is sent', (tester) async {
    await pump(tester, submitting: true);

    await slide(tester, 1);

    verifyNever(() => bloc.add(any()));
    expect(
      tester.widget<SlideToConfirm>(find.byType(SlideToConfirm)).onConfirmed,
      isNull,
    );
  });

  testWidgets('the slider is off unless the driver has arrived', (
    tester,
  ) async {
    await pump(tester, status: RideStatus.driverArriving);

    expect(
      tester.widget<SlideToConfirm>(find.byType(SlideToConfirm)).onConfirmed,
      isNull,
    );
  });

  testWidgets('the wait counts up each second', (tester) async {
    await pump(tester);

    clock.advance(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('1:07'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('fits at 360 dp and text scale 1.3 (dark: $dark)', (
      tester,
    ) async {
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
      expect(find.text('Slide to start trip'), findsOneWidget);
    });
  }
}
