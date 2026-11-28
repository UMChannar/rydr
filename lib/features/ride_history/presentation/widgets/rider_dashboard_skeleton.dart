import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/skeleton_box.dart';

/// Placeholder for the rider dashboard while it loads.
class RiderDashboardSkeleton extends StatelessWidget {
  const RiderDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.riderDashboardLoadingSemantics,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonBox(
              height: AppSizes.rideSummarySkeleton,
              radius: AppRadius.lg,
            ),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: AppSizes.chartHeight, radius: AppRadius.lg),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: AppSizes.avatarSmall),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(height: AppSizes.avatarSmall),
          ],
        ),
      ),
    );
  }
}
