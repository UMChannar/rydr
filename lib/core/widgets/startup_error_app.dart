import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/theme/app_theme.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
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
      home: _StartupErrorBody(onRetry: onRetry),
    );
  }
}

class _StartupErrorBody extends StatefulWidget {
  const _StartupErrorBody({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  State<_StartupErrorBody> createState() => _StartupErrorBodyState();
}

class _StartupErrorBodyState extends State<_StartupErrorBody> {
  var _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    try {
      await widget.onRetry();
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = context.textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  size: AppSizes.feedbackIcon,
                  color: context.colorScheme.error,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.startupErrorTitle,
                  style: textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.startupErrorMessage,
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: _retrying ? null : _retry,
                  child: Text(l10n.startupErrorRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
