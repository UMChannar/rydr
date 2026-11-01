import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/startup_error_body.dart';
import 'package:rydr/l10n/app_localizations.dart';

/// Minimal app shown when startup fails. It has its own [MaterialApp] and
/// needs no DI or router, because those may be what failed.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  final Future<void> Function() onRetry;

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
      home: StartupErrorBody(onRetry: onRetry),
    );
  }
}
