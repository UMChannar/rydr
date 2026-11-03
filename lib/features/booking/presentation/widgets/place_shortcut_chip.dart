import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A pill button: an icon and a short label.
class PlaceShortcutChip extends StatelessWidget {
  const PlaceShortcutChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
    this.onLongPress,
    this.longPressHint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;
  final VoidCallback? onLongPress;

  /// Read out by screen readers for the long-press action.
  final String? longPressHint;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      onLongPressHint: longPressHint,
      child: Material(
        color: colors.surface,
        shape: StadiumBorder(
          side: BorderSide(color: colors.outline, width: AppSizes.borderThin),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: AppSizes.reasonIcon,
                    color: iconColor ?? colors.ink,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
