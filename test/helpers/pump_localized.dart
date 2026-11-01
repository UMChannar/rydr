import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension PumpLocalized on WidgetTester {
  Future<void> pumpLocalized(Widget child) {
    view.physicalSize = const Size(360, 740);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    return pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }
}
