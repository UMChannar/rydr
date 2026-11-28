import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trip_row.dart';

/// The newest trips with a link to the whole history.
class EarningsRecentTrips extends StatelessWidget {
  const EarningsRecentTrips({super.key, required this.trips});

  final List<Ride> trips;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.earningsRecentTrips,
                style: context.textTheme.titleMedium,
              ),
            ),
            TextButton(
              onPressed: () => context.push(Routes.driverTrips),
              child: Text(l10n.earningsSeeAll),
            ),
          ],
        ),
        for (final trip in trips) DriverTripRow(ride: trip),
      ],
    );
  }
}
