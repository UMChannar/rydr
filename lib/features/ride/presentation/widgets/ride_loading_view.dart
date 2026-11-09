import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Placeholder blocks in the shape of the ride screen while the ride loads.
class RideLoadingView extends StatelessWidget {
  const RideLoadingView({super.key});

  static const double _cardHeight = 180;

  @override
  Widget build(BuildContext context) {
    final raised = context.appColors.raised;
    BoxDecoration block(double radius) => BoxDecoration(
      color: raised,
      borderRadius: BorderRadius.circular(radius),
    );
    return Semantics(
      label: context.l10n.rideLoadingSemantics,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: 0.6,
                child: DecoratedBox(
                  decoration: block(AppRadius.sm),
                  child: const SizedBox(height: AppSizes.skeletonTitle * 2),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DecoratedBox(
                decoration: block(AppRadius.sm),
                child: const SizedBox(
                  width: double.infinity,
                  height: AppSizes.skeletonSubtitle,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              DecoratedBox(
                decoration: block(AppRadius.lg),
                child: const SizedBox(
                  width: double.infinity,
                  height: _cardHeight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
