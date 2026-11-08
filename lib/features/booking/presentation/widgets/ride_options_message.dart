import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A short centred note inside the trip sheet, with an optional retry. The
/// shared empty and error views are full screen and too tall for a sheet.
class RideOptionsMessage extends StatelessWidget {
  const RideOptionsMessage({
    super.key,
    required this.icon,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final retry = onRetry;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: AppSizes.emptyIcon,
            color: retry == null ? colors.muted : context.colorScheme.error,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(color: colors.muted),
          ),
          if (retry != null)
            TextButton(
              onPressed: retry,
              child: Text(context.l10n.errorViewRetry),
            ),
        ],
      ),
    );
  }
}
