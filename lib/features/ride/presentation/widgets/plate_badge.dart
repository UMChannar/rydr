import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A number plate. A long plate or a large text scale shrinks the text
/// instead of overflowing.
class PlateBadge extends StatelessWidget {
  const PlateBadge({super.key, required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: context.l10n.ridePlateSemantics(plate),
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizes.plateMaxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.raised,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: colors.outlineStrong),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                plate,
                maxLines: 1,
                style: context.textTheme.titleSmall,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
