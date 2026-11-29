import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_type_icon.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride_history/domain/entities/ride_type_usage.dart';

/// The ride type the rider took most, and how many of their trips it was.
class RiderTopRideTypeCard extends StatelessWidget {
  const RiderTopRideTypeCard({
    super.key,
    required this.usage,
    required this.totalTrips,
  });

  final RideTypeUsage usage;
  final int totalTrips;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: colors.outline),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.raised,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: SizedBox.square(
                  dimension: AppSizes.placeTile,
                  child: Icon(usage.rideType.icon, size: AppSizes.placeIcon),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.riderDashboardTopRideType,
                      style: text.labelMedium?.copyWith(color: colors.muted),
                    ),
                    Text(
                      '${usage.rideType.label(l10n)} · '
                      '${l10n.riderDashboardRideTypeShare(usage.trips, totalTrips)}',
                      style: text.titleSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
