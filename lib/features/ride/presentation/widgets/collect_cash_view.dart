import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/services/trip_clock.dart';
import 'package:rydr/features/ride/presentation/widgets/payout_breakdown.dart';

/// The screen after the trip is completed: the fare to collect (or that the
/// rider paid by card), what the trip was and how the fare splits. The only
/// way out is Cash received or Done, which both leave the trip.
class CollectCashView extends StatelessWidget {
  const CollectCashView({super.key, required this.ride, required this.payout});

  final Ride ride;
  final DriverPayout payout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final byCard = ride.paymentMethod is CardPayment;
    final taken = ride.startedAt != null && ride.completedAt != null
        ? TripClock.elapsed(
            since: ride.startedAt!,
            now: ride.completedAt!,
          ).inSeconds
        : ride.route.durationSeconds;
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: colors.success),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          l10n.collectCashCompleted(ride.dropoff.name),
                          style: text.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    byCard ? l10n.collectCashPaidByCard : l10n.collectCashFrom,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.money(ride.fare.total),
                    textAlign: TextAlign.center,
                    style: text.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.collectCashTripStats(
                      DistanceFormatter.format(
                        ride.route.distanceMeters.toDouble(),
                      ).label(l10n),
                      l10n.tripDuration(taken),
                      ride.rideType.label(l10n),
                    ),
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  PayoutBreakdown(payout: payout),
                  const Spacer(),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: byCard
                        ? l10n.driverTripDone
                        : l10n.collectCashReceived,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
