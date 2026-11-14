import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_stat_tile.dart';

/// Trips, time online and rating for the day.
class DriverStatsRow extends StatelessWidget {
  const DriverStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: DriverStatTile(label: l10n.driverStatTrips)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: DriverStatTile(label: l10n.driverStatOnline)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: DriverStatTile(label: l10n.driverStatRating)),
        ],
      ),
    );
  }
}
