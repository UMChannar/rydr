import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// An icon over a short label that does one thing on the trip sheet, like
/// Call. With a null [onPressed] it is dimmed and does nothing, but its
/// [tooltip] still explains why.
class TripActionTile extends StatelessWidget {
  const TripActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Shown on long press and read by screen readers; defaults to [label].
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = onPressed != null;
    final color = enabled ? colors.ink : colors.muted;
    final hint = tooltip ?? label;
    return Tooltip(
      message: hint,
      child: Semantics(
        container: true,
        button: true,
        enabled: enabled,
        label: hint == label ? label : '$label. $hint',
        child: ExcludeSemantics(
          child: Material(
            color: colors.raised,
            borderRadius: BorderRadius.circular(AppRadius.md),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.tripActionTile,
                  minWidth: AppSizes.tapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, color: color, size: AppSizes.tripActionIcon),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        label,
                        style: context.textTheme.labelMedium?.copyWith(
                          color: color,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
