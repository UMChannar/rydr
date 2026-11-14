import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/widgets/cancel_ride_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/searching_radar.dart';

import '../../../../helpers/pump_localized.dart';

void main() {
  testWidgets('radar stops animating when reduced motion is enabled', (
    tester,
  ) async {
    await tester.pumpLocalized(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: SearchingRadar(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
    expect(find.byType(ExcludeSemantics), findsWidgets);
  });

  for (final dark in [false, true]) {
    testWidgets('late fee sheet fits at 360dp with large text, dark=$dark', (
      tester,
    ) async {
      await tester.pumpLocalized(
        const Scaffold(body: CancelRideSheet(status: RideStatus.driverArrived)),
        dark: dark,
        textScale: 1.3,
      );
      expect(
        find.text(
          'A cancellation fee of Rs 100 applies because your driver has arrived.',
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Other'));
      await tester.tap(find.text('Other'));
      await tester.pump();
      final confirm = find.widgetWithText(OutlinedButton, 'Cancel ride');
      await tester.ensureVisible(confirm);
      expect(tester.widget<OutlinedButton>(confirm).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }
}
