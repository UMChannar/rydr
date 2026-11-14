import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/route_dots_connector.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_end.dart';

/// The pickup and drop-off of a request on one timeline.
class IncomingRequestRoute extends StatelessWidget {
  const IncomingRequestRoute({
    super.key,
    required this.pickup,
    required this.dropoff,
    required this.pickupDistanceMeters,
  });

  final Place pickup;
  final Place dropoff;

  /// How far the pickup is from the driver; null when unknown.
  final double? pickupDistanceMeters;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final distance = pickupDistanceMeters;
    final pickupLabel = distance == null
        ? l10n.pickOnMapLabelPickup
        : l10n.incomingRequestPickupLabel(
            DistanceFormatter.format(distance).label(l10n),
          );
    return IntrinsicHeight(
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: RouteDotsConnector(),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IncomingRequestEnd(
                  label: pickupLabel,
                  // A GPS pickup whose address never resolved has no name.
                  name: pickup.name.isEmpty
                      ? l10n.placeSearchCurrentLocation
                      : pickup.name,
                ),
                const SizedBox(height: AppSpacing.lg),
                IncomingRequestEnd(
                  label: l10n.incomingRequestDropoffLabel,
                  name: dropoff.name,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
