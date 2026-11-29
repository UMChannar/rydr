import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride_history/domain/services/trip_date_kind.dart';

/// The heading of one day: its name, how many trips it had and what they paid.
class DriverTripsDayHeader extends StatelessWidget {
  const DriverTripsDayHeader({
    super.key,
    required this.day,
    required this.kind,
    required this.rides,
  });

  final DateTime day;
  final TripDateKind kind;
  final List<Ride> rides;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final name = switch (kind) {
      TripDateKind.today => l10n.driverTripsToday,
      TripDateKind.yesterday => l10n.driverTripsYesterday,
      TripDateKind.thisWeek || TripDateKind.older => DateFormat(
        'EEE, d MMM',
        Localizations.localeOf(context).toString(),
      ).format(day),
    };
    final fares = rides
        .where((ride) => ride.status == RideStatus.completed)
        .fold<int>(0, (sum, ride) => sum + ride.fare.total);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.xl,
        bottom: AppSpacing.sm,
      ),
      child: MergeSemantics(
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text(
                '${l10n.driverTripsDayCount(rides.length)} · ${l10n.money(fares)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(color: colors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
