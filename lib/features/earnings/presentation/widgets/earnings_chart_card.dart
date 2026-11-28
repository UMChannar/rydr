import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/daily_bar_chart.dart';
import 'package:rydr/features/earnings/domain/entities/daily_earnings.dart';

/// The last 7 days of earnings as bars, today highlighted.
class EarningsChartCard extends StatelessWidget {
  const EarningsChartCard({super.key, required this.daily});

  /// Oldest first.
  final List<DailyEarnings> daily;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    DailyEarnings? best;
    for (final day in daily) {
      if (day.earnings > 0 && (best == null || day.earnings > best.earnings)) {
        best = day;
      }
    }
    final label = best == null
        ? l10n.earningsChartSemanticsNone
        : l10n.earningsChartSemantics(
            DateFormat.EEEE(
              Localizations.localeOf(context).toString(),
            ).format(best.day),
            l10n.money(best.earnings),
          );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: DailyBarChart(
          bars: [for (final day in daily) (day: day.day, amount: day.earnings)],
          semanticsLabel: label,
        ),
      ),
    );
  }
}
