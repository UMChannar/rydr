import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_arrived_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/free_waiting_row.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../../helpers/pump_localized.dart';
import '../../../profile/profile_fixtures.dart';
import '../trip_actions_test_helpers.dart';

void main() {
  final arrivedAt = DateTime.utc(2026, 11, 14, 10);
  late FakeClock clock;
  var cancelled = 0;

  setUp(() {
    clock = FakeClock(arrivedAt);
    cancelled = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    DriverProfileStatus status = DriverProfileStatus.ready,
    bool withProfile = true,
    DateTime? arrived,
    bool hasArrivedAt = true,
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) => tester.pumpLocalized(
    withTripActions(
      stubTripActionsCubit(),
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: DriverArrivedSheet(
            profileStatus: status,
            profile: withProfile ? sampleDriverPublicProfile : null,
            arrivedAt: hasArrivedAt ? (arrived ?? arrivedAt) : null,
            maxHeight: size.height * 0.6,
            onCancel: () => cancelled++,
            clock: clock,
          ),
        ),
      ),
    ),
    dark: dark,
    textScale: textScale,
    size: size,
  );

  testWidgets('shows the plate to match and the car', (tester) async {
    await pump(tester);

    expect(find.text('MATCH THIS PLATE'), findsOneWidget);
    expect(find.text('ICT / AKD 305'), findsOneWidget);
    expect(find.text('Suzuki Cultus · White'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Match this plate. Number plate ICT / AKD 305'),
      findsOneWidget,
    );
  });

  testWidgets('the free waiting time counts down each second', (tester) async {
    await pump(tester);
    expect(find.text('Free waiting time'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);

    clock.advance(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2:59'), findsOneWidget);

    clock.advance(const Duration(seconds: 61));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1:58'), findsOneWidget);
  });

  testWidgets('says the time is over at zero and never goes negative', (
    tester,
  ) async {
    await pump(tester);
    clock.advance(const Duration(minutes: 3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Free waiting time is over'), findsOneWidget);
    expect(find.text('Free waiting time'), findsNothing);
    expect(find.textContaining(':'), findsNothing);

    clock.advance(const Duration(minutes: 5));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Free waiting time is over'), findsOneWidget);
    expect(find.textContaining('-'), findsNothing);
  });

  testWidgets('starts partway through when the driver arrived earlier', (
    tester,
  ) async {
    clock.advance(const Duration(seconds: 100));
    await pump(tester);
    expect(find.text('1:20'), findsOneWidget);
  });

  testWidgets('hides the row without an arrival time', (tester) async {
    await pump(tester, hasArrivedAt: false);

    expect(find.byType(FreeWaitingRow), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(find.text('Free waiting time'), findsNothing);
    expect(find.byIcon(Icons.timer_outlined), findsNothing);
  });

  testWidgets('the row alone renders nothing without an arrival time', (
    tester,
  ) async {
    await tester.pumpLocalized(
      const Scaffold(body: FreeWaitingRow(arrivedAt: null)),
    );
    expect(find.byType(Text), findsNothing);
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('cancelling names the fee and is a 48dp target', (tester) async {
    await pump(tester);

    final button = find.text('Cancel ride · Rs 100 fee applies');
    expect(button, findsOneWidget);
    expect(
      tester
          .getSize(find.ancestor(of: button, matching: find.byType(TextButton)))
          .height,
      greaterThanOrEqualTo(48),
    );
    await tester.tap(button);
    expect(cancelled, 1);
  });

  testWidgets('without a card it shows the fallback and still cancels', (
    tester,
  ) async {
    await pump(
      tester,
      status: DriverProfileStatus.unavailable,
      withProfile: false,
    );

    expect(find.text('Your driver'), findsOneWidget);
    expect(find.text('MATCH THIS PLATE'), findsNothing);
    await tester.tap(find.text('Cancel ride · Rs 100 fee applies'));
    expect(cancelled, 1);
  });

  testWidgets('shows a skeleton while the card loads', (tester) async {
    await pump(
      tester,
      status: DriverProfileStatus.loading,
      withProfile: false,
    );

    expect(find.bySemanticsLabel('Loading driver details'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360dp, 1.3 text, dark=$dark', (tester) async {
      await pump(tester, dark: dark, textScale: 1.3);
      expect(find.text('ICT / AKD 305'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a small screen scrolls instead of overflowing', (tester) async {
    await pump(tester, textScale: 1.3, size: const Size(360, 400));
    expect(tester.takeException(), isNull);
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -200),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
