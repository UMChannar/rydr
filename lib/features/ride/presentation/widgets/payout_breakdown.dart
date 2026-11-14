import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/presentation/widgets/payout_breakdown_line.dart';

/// How the fare splits: the whole fare, Rydr's demo commission and what the
/// driver keeps.
class PayoutBreakdown extends StatelessWidget {
  const PayoutBreakdown({super.key, required this.payout});

  final DriverPayout payout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            PayoutBreakdownLine(
              label: l10n.collectCashTripFare,
              amount: l10n.money(payout.fare),
            ),
            const SizedBox(height: AppSpacing.sm),
            PayoutBreakdownLine(
              label: l10n.collectCashCommission(
                DriverPayoutCalculator.commissionPercent,
              ),
              amount: l10n.collectCashCommissionAmount(
                l10n.money(payout.commission),
              ),
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            const Divider(height: AppSpacing.xl),
            PayoutBreakdownLine(
              label: l10n.collectCashYouEarn,
              amount: l10n.money(payout.earnings),
              style: text.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
