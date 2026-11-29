import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride_history/domain/entities/top_destination.dart';

/// One top destination: its name, address and the number of trips there.
class RiderDestinationRow extends StatelessWidget {
  const RiderDestinationRow({super.key, required this.destination});

  final TopDestination destination;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final text = context.textTheme;
    return MergeSemantics(
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.raised,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const SizedBox.square(
              dimension: AppSizes.placeTile,
              child: Icon(Icons.place_outlined, size: AppSizes.placeIcon),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  destination.place.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
                Text(
                  destination.place.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Text(
            context.l10n.riderDashboardTripCount(destination.trips),
            style: text.labelLarge,
          ),
        ],
      ),
    );
  }
}
