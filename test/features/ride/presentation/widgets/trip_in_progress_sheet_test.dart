import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_in_progress_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  final start = DateTime.utc(2026, 11, 14, 10);
  const progress = RouteProgress(
    fraction: 0.4,
    remainingMeters: 900,
    remaining: Duration(minutes: 2, seconds: 10),
  );
  late FakeClock clock;

  setUp(() => clock = FakeClock(start));

  String timeAfter(Duration remaining) =>
      DateFormat.jm('en').format(clock.now().add(remaining).toLocal());

  Future<void> pump(
    WidgetTester tester, {
    RouteProgress? at = progress,
    DriverProfileStatus status = DriverProfileStatus.ready,
    String dropoff = 'Faisal Mosque',
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) => tester.pumpLocalized(
    withTripActions(
      stubTripActionsCubit(),
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: TripInProgressSheet(
            dropoffName: dropoff,
            progress: at,
            profileStatus: status,
            profile: status == DriverProfileStatus.ready
                ? sampleDriverPublicProfile
                : null,
            shareText: 'trip text',
            maxHeight: size.height * 0.6,
            clock: clock,
          ),
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
    size: size,
  );

  testWidgets('shows where it ends, the minutes left and the driver', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Arriving at Faisal Mosque'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('min'), findsOneWidget);
    expect(find.text('Bilal Raza'), findsOneWidget);
    expect(find.byType(TripProgressBar), findsOneWidget);
  });

  testWidgets('the arrival time is the local time now plus the time left', (
    tester,
  ) async {
    await pump(tester);

    expect(
      find.text('ETA ${timeAfter(const Duration(minutes: 2, seconds: 10))}'),
      findsOneWidget,
    );

    clock.advance(const Duration(minutes: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(
      find.text('ETA ${timeAfter(const Duration(minutes: 2, seconds: 10))}'),
      findsOneWidget,
    );
  });

  testWidgets('the progress bar reports the share of the trip done', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    expect(
      tester.getSemantics(find.byType(TripProgressBar)).value,
      '40% of the trip done',
    );
    expect(
      find.bySemanticsLabel('Arriving in 3 minutes'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('minutes round up and never show below one', (tester) async {
    await pump(
      tester,
      at: const RouteProgress(
        fraction: 0.99,
        remainingMeters: 5,
        remaining: Duration(seconds: 3),
      ),
    );

    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('without a live position it hides minutes, time and bar', (
    tester,
  ) async {
    await pump(tester, at: null);

    expect(find.text('Arriving at Faisal Mosque'), findsOneWidget);
    expect(find.text('min'), findsNothing);
    expect(find.textContaining('ETA'), findsNothing);
    expect(find.byType(TripProgressBar), findsNothing);
    expect(find.text('Bilal Raza'), findsOneWidget);
  });

  testWidgets('a driver card that cannot load falls back', (tester) async {
    await pump(tester, status: DriverProfileStatus.unavailable);

    expect(find.text('Your driver'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp and 1.3 text, dark=$dark', (
      tester,
    ) async {
      await pump(
        tester,
        dropoff: 'Faisal Mosque and the Margalla Hills Visitor Centre',
        dark: dark,
        textScale: 1.3,
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(TripProgressBar), findsOneWidget);
    });
  }

  testWidgets('scrolls instead of overflowing on a short screen', (
    tester,
  ) async {
    await pump(tester, textScale: 1.3, size: const Size(360, 400));

    expect(tester.takeException(), isNull);
  });
}
