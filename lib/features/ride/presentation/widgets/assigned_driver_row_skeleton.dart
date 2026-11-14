import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Placeholder for [AssignedDriverRow] while the driver card loads.
class AssignedDriverRowSkeleton extends StatelessWidget {
  const AssignedDriverRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final raised = context.appColors.raised;
    BoxDecoration block(double radius) => BoxDecoration(
      color: raised,
      borderRadius: BorderRadius.circular(radius),
    );
    return Semantics(
      label: context.l10n.rideDriverLoadingSemantics,
      child: ExcludeSemantics(
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: raised, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: AppSizes.avatarSmall),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: DecoratedBox(
                      decoration: block(AppRadius.xs),
                      child: const SizedBox(height: AppSizes.skeletonTitle),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FractionallySizedBox(
                    widthFactor: 0.8,
                    child: DecoratedBox(
                      decoration: block(AppRadius.xs),
                      child: const SizedBox(height: AppSizes.skeletonSubtitle),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
