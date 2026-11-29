import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_stat_tile.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/widgets/online_duration_l10n.dart';

typedef _DayStats = ({int trips, Duration online, double? rating});

/// Trips, time online and rating for the day.
class DriverStatsRow extends StatelessWidget {
  const DriverStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stats = context.select<EarningsBloc, _DayStats?>(
      (bloc) => bloc.state.hasData
          ? (
              trips: bloc.state.today.trips,
              online: bloc.state.today.online,
              rating: bloc.state.rating,
            )
          : null,
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: DriverStatTile(
              label: l10n.driverStatTrips,
              value: stats?.trips.toString(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DriverStatTile(
              label: l10n.driverStatOnline,
              value: stats == null ? null : l10n.onlineDuration(stats.online),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: DriverStatTile(
              label: l10n.driverStatRating,
              value: switch (stats?.rating) {
                final rating? => NumberFormat('0.0').format(rating),
                _ => null,
              },
            ),
          ),
        ],
      ),
    );
  }
}
