import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// Placeholder cards shown while the ride options load. [single] shows one
/// card, for the collapsed trip sheet.
class RideOptionsSkeleton extends StatelessWidget {
  const RideOptionsSkeleton({super.key, this.single = false});

  final bool single;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: context.l10n.rideOptionsLoadingSemantics,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < (single ? 1 : RideType.values.length); i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.raised,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const SizedBox(
                  width: double.infinity,
                  height: AppSizes.rideTypeOptionHeight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
