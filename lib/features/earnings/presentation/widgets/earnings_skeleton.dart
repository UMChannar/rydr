import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/skeleton_box.dart';

/// Placeholder for the earnings screen while it loads.
class EarningsSkeleton extends StatelessWidget {
  const EarningsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.earningsLoadingSemantics,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SkeletonBox(height: AppSizes.tapTarget),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(
              height: AppSizes.rideSummarySkeleton,
              radius: AppRadius.lg,
            ),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(height: AppSizes.chartHeight, radius: AppRadius.lg),
            SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: SkeletonBox(height: AppSizes.avatarSmall)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: SkeletonBox(height: AppSizes.avatarSmall)),
                SizedBox(width: AppSpacing.md),
                Expanded(child: SkeletonBox(height: AppSizes.avatarSmall)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
