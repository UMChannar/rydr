import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/l10n/app_localizations.dart';

class RydrApp extends StatelessWidget {
  const RydrApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }
}
