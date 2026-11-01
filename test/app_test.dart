import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/app.dart';
import 'package:rydr/core/router/app_router.dart';

void main() {
  testWidgets('shows the theme preview page', (tester) async {
    await tester.pumpWidget(RydrApp(router: createAppRouter()));

    expect(find.text('Theme preview'), findsOneWidget);
  });

  testWidgets('follows the platform dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(RydrApp(router: createAppRouter()));

    final context = tester.element(find.text('Theme preview'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
