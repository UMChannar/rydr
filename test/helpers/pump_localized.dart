import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension PumpLocalized on WidgetTester {
  Future<void> pumpLocalized(
    Widget child, {
    bool dark = false,
    double textScale = 1,
  }) {
    view.physicalSize = const Size(360, 740);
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
}
