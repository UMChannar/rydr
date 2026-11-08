import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_options_section.dart';
import 'package:rydr/features/booking/presentation/widgets/route_stats_line.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_ends_section.dart';

/// The expanded body of the trip sheet: both ends of the trip, the route
/// stats and every ride type.
class TripSheetDetails extends StatelessWidget {
  const TripSheetDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.rideOptionsTitle,
            style: context.textTheme.headlineSmall,
          ),
          const TripEndsSection(),
          const RouteStatsLine(),
          const RideOptionsSection(),
        ],
      ),
    );
  }
}
