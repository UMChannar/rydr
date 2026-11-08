import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';

/// "6.4 km · 18 min" and, when a driver is nearby, "Arrive by 7:42 PM" for
/// the selected ride type. Empty until there is a quote.
class RouteStatsLine extends StatelessWidget {
  const RouteStatsLine({super.key, this.topPadding = AppSpacing.md});

  final double topPadding;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final locale = Localizations.localeOf(context).toString();
    return BlocBuilder<RideOptionsBloc, RideOptionsState>(
      buildWhen: (previous, current) =>
          previous.quote != current.quote ||
          previous.selectedType != current.selectedType,
      builder: (context, state) {
        final quote = state.quote;
        if (quote == null) return const SizedBox.shrink();
        final arrival = state.selectedArrival;
        final distance = DistanceFormatter.format(
          quote.route.distanceMeters.toDouble(),
        ).label(l10n);
        return Padding(
          padding: EdgeInsets.only(top: topPadding),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              children: [
                Text(
                  l10n.rideOptionsRouteStats(
                    distance,
                    l10n.tripDuration(quote.route.durationSeconds),
                  ),
                  style: text.titleSmall,
                ),
                if (arrival != null)
                  Text(
                    l10n.rideOptionsArriveBy(
                      DateFormat.jm(locale).format(arrival.toLocal()),
                    ),
                    style: text.bodyMedium?.copyWith(color: colors.muted),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
