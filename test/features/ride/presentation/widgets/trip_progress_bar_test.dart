import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

import '../../../../helpers/pump_localized.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    double fraction, {
    bool reduceMotion = false,
    bool dark = false,
  }) => tester.pumpLocalized(
    Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(disableAnimations: reduceMotion),
        child: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: TripProgressBar(fraction: fraction),
          ),
        ),
      ),
    ),
    dark: dark,
  );

  double shown(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;

  testWidgets('starts at its value and glides to a new one', (tester) async {
    await pump(tester, 0.2);
    expect(shown(tester), 0.2);

    await pump(tester, 0.8);
    await tester.pump();
    expect(shown(tester), closeTo(0.2, 0.05));
    await tester.pump(const Duration(milliseconds: 125));
    expect(shown(tester), inExclusiveRange(0.3, 0.7));
    await tester.pump(const Duration(milliseconds: 200));
    expect(shown(tester), 0.8);
  });

  testWidgets('jumps to a new value under reduced motion', (tester) async {
    await pump(tester, 0.2, reduceMotion: true);
    await pump(tester, 0.8, reduceMotion: true);
    await tester.pump();

    expect(shown(tester), 0.8);
  });

  testWidgets('reports the percentage as its semantics value', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, 0.4);

    expect(
      tester.getSemantics(find.byType(TripProgressBar)).value,
      '40% of the trip done',
    );
    handle.dispose();
  });

  for (final (fraction, percent) in [(-1.0, 0), (2.0, 100)]) {
    testWidgets('clamps $fraction to $percent%', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, fraction);

      expect(shown(tester), percent / 100);
      expect(
        tester.getSemantics(find.byType(TripProgressBar)).value,
        '$percent% of the trip done',
      );
      handle.dispose();
    });
  }
}
