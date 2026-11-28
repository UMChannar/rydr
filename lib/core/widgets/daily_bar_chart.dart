import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A bar chart with one bar for each day, oldest first. The last bar (today)
/// is highlighted and the weekday initial sits under each bar. Amounts are in
/// minor units. [semanticsLabel] describes the chart for screen readers, which
/// skip the drawing itself.
class DailyBarChart extends StatelessWidget {
  const DailyBarChart({
    super.key,
    required this.bars,
    required this.semanticsLabel,
  });

  final List<({DateTime day, int amount})> bars;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = context.colorScheme.primary;
    final labelStyle = context.textTheme.labelSmall?.copyWith(
      color: colors.muted,
    );
    final locale = Localizations.localeOf(context).toString();
    final initials = DateFormat('EEEEE', locale);
    final allZero = bars.every((bar) => bar.amount == 0);
    final chart = SizedBox(
      height: AppSizes.chartHeight,
      child: BarChart(
        BarChartData(
          maxY: allZero ? 1 : null,
          minY: 0,
          barTouchData: const BarTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            topTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= bars.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    child: Text(
                      initials.format(bars[index].day),
                      style: labelStyle,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < bars.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: bars[i].amount.toDouble(),
                    width: AppSizes.chartBarWidth,
                    color: i == bars.length - 1 ? primary : colors.chartBar,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xs),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(child: chart),
    );
  }
}
