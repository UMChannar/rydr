import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/earnings/domain/entities/daily_earnings.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';

/// The earnings of the selected period, with the days it covers.
class EarningsHeroCard extends StatelessWidget {
  const EarningsHeroCard({
    super.key,
    required this.period,
    required this.earnings,
    required this.daily,
  });

  final EarningsPeriod period;

  /// In paisa.
  final int earnings;

  /// The last 7 days, oldest first; today is the last one.
  final List<DailyEarnings> daily;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final format = DateFormat.MMMd(Localizations.localeOf(context).toString());
    final caption = daily.isEmpty
        ? ''
        : switch (period) {
            EarningsPeriod.today => l10n.earningsHeroToday(
              format.format(daily.last.day),
            ),
            EarningsPeriod.last7Days => l10n.earningsHeroRange(
              format.format(daily.first.day),
              format.format(daily.last.day),
            ),
          };
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.strong,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                caption,
                style: text.labelLarge?.copyWith(color: colors.onStrong),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.money(earnings),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.displaySmall?.copyWith(
                  color: colors.onStrongAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.earningsHeroNote(DriverPayoutCalculator.commissionPercent),
                style: text.bodySmall?.copyWith(color: colors.onStrong),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
