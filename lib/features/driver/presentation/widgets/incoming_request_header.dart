import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/features/driver/presentation/widgets/countdown_ring.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';

/// The countdown, the ride type, the fare and how the trip is paid.
class IncomingRequestHeader extends StatelessWidget {
  const IncomingRequestHeader({
    super.key,
    required this.ride,
    required this.secondsLeft,
  });

  final Ride ride;
  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final summary = l10n.incomingRequestTripSummary(
      ride.paymentMethod.label(l10n),
      DistanceFormatter.format(ride.route.distanceMeters.toDouble())
          .label(l10n),
      l10n.tripDuration(ride.route.durationSeconds),
    );
    return Row(
      children: [
        CountdownRing(
          secondsLeft: secondsLeft,
          totalSeconds: RideTimeouts.driverResponse.inSeconds,
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.incomingRequestTitle(ride.rideType.label(l10n)),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium?.copyWith(
                  color: context.appColors.accent,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.money(ride.fare.total),
                  style: text.displaySmall,
                ),
              ),
              Text(
                summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: context.appColors.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
