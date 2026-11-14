import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Today's earnings. Shows a dash until earnings exist (Milestone 6).
class DriverEarningsPill extends StatelessWidget {
  const DriverEarningsPill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return Semantics(
      label: '${l10n.driverTodayLabel}, ${l10n.driverStatUnavailableSemantics}',
      excludeSemantics: true,
      child: Material(
        color: colors.surface,
        shape: const StadiumBorder(),
        elevation: AppSizes.mapControlElevation,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.mapControl),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.driverTodayLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(color: colors.muted),
                ),
                Text(
                  l10n.driverStatUnavailable,
                  maxLines: 1,
                  style: text.titleMedium?.copyWith(color: colors.accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
