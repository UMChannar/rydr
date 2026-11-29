import 'package:bloc_test/bloc_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/widgets/daily_bar_chart.dart';
import 'package:rydr/core/widgets/skeleton_box.dart';
import 'package:rydr/features/earnings/domain/entities/daily_earnings.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_summary.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_view.dart';

import '../../../../helpers/pump_localized.dart';
import '../../earnings_fixtures.dart';

class _MockBloc extends MockBloc<EarningsEvent, EarningsState>
    implements EarningsBloc {}

void main() {
  late _MockBloc bloc;

  // Saturday 28 Nov 2026 is today; the best day is Wednesday 25 Nov.
  final daily = [
    for (var i = 0; i < 7; i++)
      DailyEarnings(
        day: DateTime(2026, 11, 22 + i),
        earnings: const [1000, 2000, 3000, 90000, 5000, 6000, 40000][i],
      ),
  ];

  const today = EarningsSummary(
    earnings: 40000,
    trips: 2,
    online: Duration(hours: 3, minutes: 5),
    averageFare: 25000,
  );
  const week = EarningsSummary(
    earnings: 147000,
    trips: 11,
    online: Duration(hours: 20),
    averageFare: null,
  );

  setUpAll(() => registerFallbackValue(const EarningsRefreshRequested()));

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.state).thenReturn(const EarningsState());
  });

  EarningsState success({EarningsPeriod period = EarningsPeriod.today}) =>
      EarningsState(
        status: EarningsStatus.success,
        period: period,
        today: today,
        week: week,
        daily: daily,
        recentTrips: [
          tripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 28, 10)),
        ],
      );

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
    GoRouter? router,
  }) {
    final page = BlocProvider<EarningsBloc>.value(
      value: bloc,
      child: const EarningsView(),
    );
    if (router != null) {
      return tester.pumpLocalizedRouter(
        router,
        dark: dark,
        textScale: textScale,
      );
    }
    return tester.pumpLocalized(page, dark: dark, textScale: textScale);
  }

  testWidgets('loading shows the skeleton', (tester) async {
    when(
      () => bloc.state,
    ).thenReturn(const EarningsState(status: EarningsStatus.loading));
    await pump(tester);

    expect(find.byType(SkeletonBox), findsWidgets);
    expect(find.byType(BarChart), findsNothing);
  });

  testWidgets('success shows the total, the chart and the tiles', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(success());
    await pump(tester);

    expect(find.text('Today, Nov 28'), findsOneWidget);
    expect(find.text('Rs 400'), findsWidgets);
    expect(
      find.text('After the 15% Rydr fee, tips included'),
      findsOneWidget,
    );
    expect(find.byType(BarChart), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
    expect(find.text('3h 5m'), findsOneWidget);
    expect(find.text('Rs 250'), findsOneWidget);
    expect(find.text('Recent trips'), findsOneWidget);
  });

  testWidgets('the chart names the highest day for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    when(() => bloc.state).thenReturn(success());
    await pump(tester);

    expect(
      find.bySemanticsLabel(
        'Earnings for the last 7 days. Best day: Wednesday, Rs 900',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<DailyBarChart>(find.byType(DailyBarChart)).bars,
      hasLength(7),
    );
    handle.dispose();
  });

  testWidgets('the period toggle asks for the other period', (tester) async {
    when(() => bloc.state).thenReturn(success());
    await pump(tester);

    await tester.tap(find.text('Last 7 days'));

    verify(
      () => bloc.add(const EarningsPeriodSelected(EarningsPeriod.last7Days)),
    ).called(1);
  });

  testWidgets('the last 7 days period shows its total and range', (
    tester,
  ) async {
    when(() => bloc.state)
        .thenReturn(success(period: EarningsPeriod.last7Days));
    await pump(tester);

    expect(find.text('Nov 22 – Nov 28'), findsOneWidget);
    expect(find.text('Rs 1,470'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('empty offers to go online, which goes back', (tester) async {
    when(
      () => bloc.state,
    ).thenReturn(const EarningsState(status: EarningsStatus.empty));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => TextButton(
            onPressed: () => context.push('/earnings'),
            child: const Text('open'),
          ),
        ),
        GoRoute(
          path: '/earnings',
          builder: (context, state) => BlocProvider<EarningsBloc>.value(
            value: bloc,
            child: const EarningsView(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pump(tester, router: router);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('No earnings yet'), findsOneWidget);
    await tester.tap(find.text('Go online'));
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget);
  });

  testWidgets('failure shows the error and retry refreshes', (tester) async {
    when(() => bloc.state).thenReturn(
      const EarningsState(
        status: EarningsStatus.failure,
        failure: ServerFailure(),
      ),
    );
    await pump(tester);

    expect(find.text("We couldn't load your earnings."), findsOneWidget);
    await tester.tap(find.text('Try again'));

    verify(() => bloc.add(const EarningsRefreshRequested())).called(1);
  });

  for (final dark in [false, true]) {
    testWidgets('no overflow at 360 dp, 1.3 text, dark=$dark', (tester) async {
      when(() => bloc.state).thenReturn(success());
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
    });
  }
}
