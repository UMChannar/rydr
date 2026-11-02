import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/step_progress_bar.dart';

import '../../helpers/pump_localized.dart';

void main() {
  testWidgets('renders one segment per step with a semantics label', (
    tester,
  ) async {
    await tester.pumpLocalized(
      const Scaffold(
        body: StepProgressBar(current: 2, total: 3, semanticsLabel: 'Step 2'),
      ),
    );

    expect(find.byType(AnimatedContainer), findsNWidgets(3));
    expect(find.bySemanticsLabel('Step 2'), findsOneWidget);
  });
}
