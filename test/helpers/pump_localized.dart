import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension PumpLocalized on WidgetTester {
  Future<void> pumpLocalized(
    Widget child, {
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) {
    view.physicalSize = size;
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: child,
      ),
    );
  }

  /// Like [pumpLocalized] but inside a [MaterialApp.router], for screens that
  /// push and pop routes. [wrap] puts providers above the navigator.
  Future<void> pumpLocalizedRouter(
    GoRouter router, {
    Widget Function(Widget child)? wrap,
    bool dark = false,
    double textScale = 1,
    Size size = const Size(360, 740),
  }) {
    view.physicalSize = size;
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    return pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: wrap == null ? child! : wrap(child!),
        ),
      ),
    );
  }
}
