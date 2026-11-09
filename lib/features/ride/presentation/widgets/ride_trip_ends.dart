import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/widgets/route_dots_connector.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_end.dart';

/// The pickup and drop-off of a ride with the route dots between them.
class RideTripEnds extends StatelessWidget {
  const RideTripEnds({super.key, required this.pickup, required this.dropoff});

  final Place pickup;
  final Place dropoff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return IntrinsicHeight(
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: RouteDotsConnector(),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A GPS pickup whose address never resolved has no name.
                RideTripEnd(
                  name: pickup.name.isEmpty
                      ? l10n.placeSearchCurrentLocation
                      : pickup.name,
                  address: pickup.address,
                ),
                const SizedBox(height: AppSpacing.md),
                RideTripEnd(name: dropoff.name, address: dropoff.address),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
