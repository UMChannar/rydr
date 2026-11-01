import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/app.dart';
import 'package:rydr/core/router/app_router.dart';
import 'package:rydr/core/router/routes.dart';

void main() {
  testWidgets('shows the theme preview page', (tester) async {
    final router = createAppRouter(initialLocation: Routes.themePreview);
    addTearDown(router.dispose);
    await tester.pumpWidget(RydrApp(router: router));

    expect(find.text('Theme preview'), findsOneWidget);
  });

  testWidgets('follows the platform dark mode', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final router = createAppRouter(initialLocation: Routes.themePreview);
    addTearDown(router.dispose);
    await tester.pumpWidget(RydrApp(router: router));

    final context = tester.element(find.text('Theme preview'));
    expect(Theme.of(context).brightness, Brightness.dark);
  });
}
