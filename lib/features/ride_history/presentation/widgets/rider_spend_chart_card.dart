import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/daily_bar_chart.dart';
import 'package:rydr/features/ride_history/domain/entities/daily_spend.dart';

/// The last 7 days of spend as bars, today highlighted.
class RiderSpendChartCard extends StatelessWidget {
  const RiderSpendChartCard({super.key, required this.daily});

  /// Oldest first.
  final List<DailySpend> daily;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    DailySpend? best;
    var total = 0;
    for (final day in daily) {
      total += day.amount;
      if (day.amount > 0 && (best == null || day.amount > best.amount)) {
        best = day;
      }
    }
    final label = best == null
        ? l10n.riderDashboardChartEmptySemantics
        : l10n.riderDashboardChartSemantics(
            l10n.money(total),
            DateFormat.EEEE(
              Localizations.localeOf(context).toString(),
            ).format(best.day),
            l10n.money(best.amount),
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.riderDashboardLast7Days,
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            DailyBarChart(
              bars: [
                for (final day in daily) (day: day.day, amount: day.amount),
              ],
              semanticsLabel: label,
            ),
          ],
        ),
      ),
    );
  }
}
