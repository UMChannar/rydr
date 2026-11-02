import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Decorative ride type row used in the book slide illustration.
class RideOptionPreviewRow extends StatelessWidget {
  const RideOptionPreviewRow({
    super.key,
    required this.icon,
    required this.label,
    required this.fare,
    this.subtitle,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String fare;
  final String? subtitle;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final text = context.textTheme;
    final foreground = highlighted ? scheme.onPrimary : colors.onStrong;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: highlighted
            ? scheme.primary
            : colors.onStrong.withValues(alpha: AppOpacity.tintFaint),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: highlighted
                    ? colors.strong
                    : colors.onStrong.withValues(alpha: AppOpacity.tintSoft),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox.square(
                dimension: AppSizes.previewIconTile,
                child: Icon(
                  icon,
                  color: highlighted ? colors.onStrongAccent : colors.onStrong,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: text.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: text.bodySmall?.copyWith(
                        color: foreground.withValues(
                          alpha: AppOpacity.secondaryText,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              fare,
              style: text.titleLarge?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
