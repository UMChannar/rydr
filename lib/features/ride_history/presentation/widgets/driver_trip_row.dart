import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// One trip of the driver: the route, when and how far (or why it was
/// cancelled), what it paid and how.
class DriverTripRow extends StatelessWidget {
  const DriverTripRow({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final completed = ride.status == RideStatus.completed;
    final time = DateFormat.jm(Localizations.localeOf(context).toString())
        .format((ride.completedAt ?? ride.requestedAt).toLocal());
    final distance = DistanceFormatter.format(
      ride.route.distanceMeters.toDouble(),
    ).label(l10n);
    final stars = ride.driverReview?.stars;
    final meta = switch (ride.status) {
      RideStatus.completed when stars != null => l10n.driverTripMetaRated(
        time,
        distance,
        stars,
      ),
      RideStatus.completed => l10n.driverTripMeta(time, distance),
      RideStatus.cancelledByDriver => l10n.driverTripRowYouCancelled,
      _ => l10n.driverTripRowRiderCancelled,
    };
    final payment = completed
        ? switch (ride.paymentMethod) {
            CashPayment() => l10n.paymentMethodCash,
            CardPayment() => l10n.paymentMethodCard,
          }
        : l10n.paymentNone;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: completed ? colors.successContainer : colors.raised,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox.square(
                dimension: AppSizes.placeTile,
                child: Icon(
                  completed ? Icons.check : Icons.close,
                  size: AppSizes.placeIcon,
                  color: completed ? colors.success : colors.muted,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.driverTripRoute(ride.pickup.name, ride.dropoff.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.money(completed ? ride.fare.total : 0),
                  maxLines: 1,
                  style: text.titleSmall,
                ),
                Text(
                  payment,
                  maxLines: 1,
                  style: text.bodySmall?.copyWith(color: colors.muted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
