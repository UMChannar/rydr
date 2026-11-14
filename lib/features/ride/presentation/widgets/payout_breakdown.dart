import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';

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
    Widget line(String label, String amount, {TextStyle? style}) =>
        MergeSemantics(
          child: Row(
            children: [
              Expanded(child: Text(label, style: style ?? text.bodyMedium)),
              const SizedBox(width: AppSpacing.md),
              Text(amount, style: style ?? text.bodyMedium),
            ],
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.raised,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            line(l10n.collectCashTripFare, l10n.money(payout.fare)),
            const SizedBox(height: AppSpacing.sm),
            line(
              l10n.collectCashCommission(
                DriverPayoutCalculator.commissionPercent,
              ),
              '-${l10n.money(payout.commission)}',
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            const Divider(height: AppSpacing.xl),
            line(
              l10n.collectCashYouEarn,
              l10n.money(payout.earnings),
              style: text.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
