import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Placeholder rows shown while places load.
class PlaceListSkeleton extends StatelessWidget {
  const PlaceListSkeleton({super.key, this.rows = 4});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final block = BoxDecoration(
      color: colors.raised,
      borderRadius: BorderRadius.circular(AppRadius.xs),
    );
    return Semantics(
      label: context.l10n.placeSearchLoadingSemantics,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < rows; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.raised,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: const SizedBox.square(
                        dimension: AppSizes.placeTile,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.6,
                            child: DecoratedBox(
                              decoration: block,
                              child: const SizedBox(
                                height: AppSizes.skeletonTitle,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          FractionallySizedBox(
                            widthFactor: 0.4,
                            child: DecoratedBox(
                              decoration: block,
                              child: const SizedBox(
                                height: AppSizes.skeletonSubtitle,
                              ),
                            ),
                          ),
                        ],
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
