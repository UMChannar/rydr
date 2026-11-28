import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/skeleton_box.dart';

/// Placeholder rows while the driver's trips load.
class DriverTripsSkeleton extends StatelessWidget {
  const DriverTripsSkeleton({super.key});

  static const _rows = 5;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.driverTripsLoadingSemantics,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < _rows; i++)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Row(
                  children: [
                    SkeletonBox(
                      width: AppSizes.placeTile,
                      height: AppSizes.placeTile,
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FractionallySizedBox(
                            widthFactor: 0.7,
                            child: SkeletonBox(height: AppSizes.skeletonTitle),
                          ),
                          SizedBox(height: AppSpacing.sm),
                          FractionallySizedBox(
                            widthFactor: 0.5,
                            child: SkeletonBox(
                              height: AppSizes.skeletonSubtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SkeletonBox(
                      width: AppSizes.avatarSmall,
                      height: AppSizes.skeletonTitle,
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
