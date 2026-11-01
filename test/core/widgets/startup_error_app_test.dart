import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/widgets/startup_error_app.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('renders title, message and button in $brightness', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(StartupErrorApp(onRetry: () async {}));

      expect(find.text("Couldn't start Rydr"), findsOneWidget);
      expect(
        find.text(
          'Something went wrong while starting the app. Please try again.',
        ),
        findsOneWidget,
      );
      expect(find.widgetWithText(FilledButton, 'Try again'), findsOneWidget);
      final context = tester.element(find.text("Couldn't start Rydr"));
      expect(Theme.of(context).brightness, brightness);
    });
  }

  testWidgets('tapping the button calls onRetry', (tester) async {
    var calls = 0;
    await tester.pumpWidget(StartupErrorApp(onRetry: () async => calls++));

    await tester.tap(find.text('Try again'));
    await tester.pump();

    expect(calls, 1);
  });

  testWidgets('disables the button while a retry is running', (tester) async {
    final completer = Completer<void>();
    var calls = 0;
    await tester.pumpWidget(
      StartupErrorApp(
        onRetry: () {
          calls++;
          return completer.future;
        },
      ),
    );

    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.tap(find.text('Try again'), warnIfMissed: false);
    await tester.pump();

    expect(calls, 1);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    completer.complete();
    await tester.pump();

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });
}
