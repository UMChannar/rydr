import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/widgets/daily_bar_chart.dart';

import '../../helpers/pump_localized.dart';

List<({DateTime day, int amount})> _bars(List<int> amounts) => [
  for (var i = 0; i < amounts.length; i++)
    (day: DateTime(2026, 11, 12 + i), amount: amounts[i]),
];

void main() {
  BarChartData data(WidgetTester tester) =>
      tester.widget<BarChart>(find.byType(BarChart)).data;

  Future<void> pump(
    WidgetTester tester,
    List<int> amounts, {
    bool dark = false,
  }) => tester.pumpLocalized(
    Scaffold(
      body: DailyBarChart(bars: _bars(amounts), semanticsLabel: 'Best: Sat'),
    ),
    dark: dark,
  );

  testWidgets('draws one chart with a group for each bar', (tester) async {
    await pump(tester, [100, 200, 0, 50, 400, 10, 300]);

    expect(find.byType(BarChart), findsOneWidget);
    expect(data(tester).barGroups, hasLength(7));
    expect(
      data(tester).barGroups.map((g) => g.barRods.single.toY),
      [100, 200, 0, 50, 400, 10, 300],
    );
  });

  testWidgets('highlights only the last bar', (tester) async {
    await pump(tester, [100, 200, 300]);
    final context = tester.element(find.byType(DailyBarChart));
    final primary = Theme.of(context).colorScheme.primary;
    final other = Theme.of(context).extension<AppColors>()!.chartBar;

    final colors = data(tester).barGroups.map((g) => g.barRods.single.color);
    expect(colors, [other, other, primary]);
  });

  testWidgets('uses the dark bar colour in the dark theme', (tester) async {
    await pump(tester, [100, 200], dark: true);

    expect(
      data(tester).barGroups.first.barRods.single.color,
      AppColors.dark.chartBar,
    );
  });

  testWidgets('exposes the semantics label', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, [100, 200]);

    expect(find.bySemanticsLabel('Best: Sat'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('shows the weekday initials', (tester) async {
    await pump(tester, [1, 2, 3, 4, 5, 6, 7]);

    // 12 Nov 2026 is a Thursday.
    expect(find.text('T'), findsNWidgets(2));
    expect(find.text('F'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('renders when every amount is zero', (tester) async {
    await pump(tester, List.filled(7, 0));

    expect(tester.takeException(), isNull);
    expect(data(tester).maxY, 1);
    expect(data(tester).barGroups, hasLength(7));
  });
}
