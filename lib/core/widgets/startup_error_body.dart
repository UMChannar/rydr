import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Error message and retry button shown when startup fails.
/// Disables the button while [onRetry] runs.
class StartupErrorBody extends StatefulWidget {
  const StartupErrorBody({super.key, required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  State<StartupErrorBody> createState() => _StartupErrorBodyState();
}

class _StartupErrorBodyState extends State<StartupErrorBody> {
  var _retrying = false;

  Future<void> _retry() async {
    // Two taps can land in one frame, before the button rebuilds disabled.
    if (_retrying) return;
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
