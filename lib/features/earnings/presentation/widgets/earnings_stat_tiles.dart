import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_stat_tile.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/earnings/presentation/widgets/online_duration_l10n.dart';

/// Trips, time online and average fare of the selected period.
class EarningsStatTiles extends StatelessWidget {
  const EarningsStatTiles({super.key, required this.summary});

  final EarningsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final averageFare = summary.averageFare;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: DriverStatTile(
              label: l10n.earningsStatTrips,
              value: summary.trips.toString(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DriverStatTile(
              label: l10n.earningsStatOnline,
              value: l10n.onlineDuration(summary.online),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DriverStatTile(
              label: l10n.earningsStatAvgFare,
              value: averageFare == null ? null : l10n.money(averageFare),
            ),
          ),
        ],
      ),
    );
  }
}
