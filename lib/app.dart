import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/theme/preview/theme_preview_page.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/l10n/app_localizations.dart';

class RydrApp extends StatelessWidget {
  const RydrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      home: const ThemePreviewPage(),
    );
  }
}
