import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_fare_row.dart';

/// The bottom sheet once the trip is over: the fare, how it is paid and a way
/// back home. It scrolls inside [maxHeight] when text is large.
class RideCompletedSheet extends StatelessWidget {
  const RideCompletedSheet({
    super.key,
    required this.ride,
    required this.maxHeight,
  });

  final Ride ride;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final fare = l10n.money(ride.fare.total);
    final (icon, payment) = switch (ride.paymentMethod) {
      CashPayment() => (
        Icons.payments_outlined,
        l10n.rideCompletedPayCash(fare),
      ),
      CardPayment() => (
        Icons.credit_card_outlined,
        l10n.rideCompletedPaidCard(fare),
      ),
    };
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.rideCompletedTitle,
                  style: text.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.lg),
                RideFareRow(ride: ride),
                const Divider(height: AppSpacing.xl),
                Row(
                  children: [
                    Icon(icon, color: colors.muted),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(child: Text(payment, style: text.bodyMedium)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: l10n.rideDone,
                  onPressed: () => context.go(Routes.riderHome),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
