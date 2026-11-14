import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/slide_to_confirm.dart';

import '../../helpers/pump_localized.dart';

void main() {
  const label = 'Slide to start trip';
  // 360 dp wide, 24 dp of padding each side: a 312 dp track.
  const trackWidth = 312.0;
  // Knob 56 plus 4 dp of padding each side.
  const travel = trackWidth - 56 - 8;

  Future<void> pump(
    WidgetTester tester,
    VoidCallback? onConfirmed, {
    double textScale = 1,
    bool dark = false,
    int resetToken = 0,
  }) => tester.pumpLocalized(
    Padding(
      padding: const EdgeInsets.all(24),
      child: Align(
        alignment: Alignment.center,
        child: SlideToConfirm(
          label: label,
          onConfirmed: onConfirmed,
          resetToken: resetToken,
        ),
      ),
    ),
    textScale: textScale,
    dark: dark,
  );

  Finder knob() => find.byIcon(Icons.chevron_right);

  Future<void> drag(WidgetTester tester, double fraction) async {
    final gesture = await tester.startGesture(tester.getCenter(knob()));
    await gesture.moveBy(Offset(travel * fraction, 0));
    await tester.pump();
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a drag past the threshold confirms once', (tester) async {
    var confirmed = 0;
    await pump(tester, () => confirmed++);

    await drag(tester, 0.9);

    expect(confirmed, 1);
    await drag(tester, 0.9);
    expect(confirmed, 1);
  });

  testWidgets('the threshold is 85 percent of the track', (tester) async {
    expect(SlideToConfirm.confirmThreshold, 0.85);
  });

  testWidgets('a drag just short of the threshold springs back', (
    tester,
  ) async {
    var confirmed = 0;
    await pump(tester, () => confirmed++);
    final start = tester.getCenter(knob());

    await drag(tester, 0.8);

    expect(confirmed, 0);
    expect((tester.getCenter(knob()) - start).dx.abs(), lessThan(10));
  });

  testWidgets('the knob follows the finger', (tester) async {
    await pump(tester, () {});
    final start = tester.getCenter(knob());

    final gesture = await tester.startGesture(start);
    await gesture.moveBy(const Offset(100, 0));
    await tester.pump();

    expect(tester.getCenter(knob()).dx - start.dx, closeTo(100, 1));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  });

  testWidgets('an assistive tap confirms', (tester) async {
    final handle = tester.ensureSemantics();
    var confirmed = 0;
    await pump(tester, () => confirmed++);

    expect(
      tester.getSemantics(find.bySemanticsLabel(label)),
      isSemantics(
        label: label,
        isButton: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    tester.semantics.tap(find.semantics.byAction(SemanticsAction.tap).first);
    await tester.pump(const Duration(milliseconds: 400));

    expect(confirmed, 1);
    handle.dispose();
  });

  testWidgets('without a callback it is disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, null);
    final start = tester.getCenter(knob());

    await drag(tester, 1);

    expect(tester.getCenter(knob()), start);
    expect(
      tester.getSemantics(find.bySemanticsLabel(label)),
      isSemantics(label: label, isButton: true, hasTapAction: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel(label)),
      isNot(isSemantics(isEnabled: true)),
    );
    handle.dispose();
  });

  testWidgets('it resets when enabled again after a confirm', (tester) async {
    await pump(tester, () {});
    final start = tester.getCenter(knob());
    await drag(tester, 1);
    expect(tester.getCenter(knob()).dx - start.dx, greaterThan(travel - 5));

    await pump(tester, null);
    await pump(tester, () {});
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect((tester.getCenter(knob()) - start).dx.abs(), lessThan(10));
  });

  testWidgets('it resets when the reset token changes', (tester) async {
    var confirmed = 0;
    await pump(tester, () => confirmed++);
    final start = tester.getCenter(knob());
    await drag(tester, 1);
    expect(confirmed, 1);

    await pump(tester, () => confirmed++, resetToken: 1);
    await tester.pump(const Duration(milliseconds: 400));

    expect((tester.getCenter(knob()) - start).dx.abs(), lessThan(10));
    await drag(tester, 1);
    expect(confirmed, 2);
  });

  testWidgets('the idle knob nudges while animations are on', (tester) async {
    await pump(tester, () {});

    expect(tester.hasRunningAnimations, isTrue);
  });

  testWidgets('reduced motion runs no nudge animation', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, () {});

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a disabled slider runs no nudge animation', (tester) async {
    await pump(tester, null);

    expect(tester.hasRunningAnimations, isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('fits at 360 dp and text scale 1.3 (dark: $dark)', (
      tester,
    ) async {
      await pump(tester, () {}, textScale: 1.3, dark: dark);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(SlideToConfirm)).height, 64);
      expect(find.text(label), findsOneWidget);
    });
  }
}
