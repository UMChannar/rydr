import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/widgets/daily_bar_chart.dart';
import 'package:rydr/core/widgets/skeleton_box.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride_history/domain/entities/daily_spend.dart';
import 'package:rydr/features/ride_history/domain/entities/ride_type_usage.dart';
import 'package:rydr/features/ride_history/domain/entities/rider_spend_summary.dart';
import 'package:rydr/features/ride_history/domain/entities/top_destination.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_state.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_dashboard_skeleton.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_dashboard_view.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_destination_row.dart';

import '../../../../helpers/pump_localized.dart';

class _MockBloc extends MockBloc<RiderDashboardEvent, RiderDashboardState>
    implements RiderDashboardBloc {}

void main() {
  late _MockBloc bloc;

  Place place(String name, String address) => Place(
    id: name,
    name: name,
    address: address,
    coordinates: const Coordinates(33.7, 73.1),
  );

  final summary = RiderSpendSummary(
    spent: 245000,
    trips: 7,
    daily: [
      for (var i = 0; i < 7; i++)
        DailySpend(
          day: DateTime(2026, 11, 22 + i),
          amount: const [0, 0, 52000, 0, 0, 62000, 52000][i],
        ),
    ],
    topRideType: const RideTypeUsage(rideType: RideType.economy, trips: 4),
    topDestinations: [
      TopDestination(
        place: place('Centaurus Mall', 'Jinnah Avenue'),
        trips: 3,
      ),
      TopDestination(
        place: place('F-7 Markaz', 'Jinnah Super Market'),
        trips: 2,
      ),
      TopDestination(
        place: place(
          'A very long destination name that has to be cut off somewhere',
          'An equally long address line that also has to be cut off',
        ),
        trips: 1,
      ),
    ],
  );

  setUpAll(() => registerFallbackValue(const RiderDashboardRetryRequested()));

  setUp(() {
    bloc = _MockBloc();
    when(() => bloc.state).thenReturn(const RiderDashboardState());
  });

  Future<void> pump(
    WidgetTester tester, {
    bool dark = false,
    double textScale = 1,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<RiderDashboardBloc>.value(
            value: bloc,
            child: const RiderDashboardView(),
          ),
        ),
        GoRoute(
          path: '/rider',
          builder: (_, _) => const Scaffold(body: Text('rider home')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpLocalizedRouter(
      router,
      dark: dark,
      textScale: textScale,
    );
    await tester.pump();
  }

  testWidgets('loading shows the skeleton', (tester) async {
    when(() => bloc.state).thenReturn(
      const RiderDashboardState(status: RiderDashboardStatus.loading),
    );
    await pump(tester);

    expect(find.byType(RiderDashboardSkeleton), findsOneWidget);
    expect(find.byType(SkeletonBox), findsWidgets);
  });

  testWidgets('success shows the figures, chart, ride type and 3 rows', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      RiderDashboardState(
        status: RiderDashboardStatus.success,
        summary: summary,
      ),
    );
    await pump(tester);

    expect(find.text('Your dashboard'), findsOneWidget);
    expect(find.text('Last 30 days'), findsOneWidget);
    expect(find.text('Rs 2,450'), findsOneWidget);
    expect(find.text('7 trips'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.byType(DailyBarChart), findsOneWidget);
    expect(find.text('Economy · 4 of 7 trips'), findsOneWidget);
    expect(find.byType(RiderDestinationRow), findsNWidgets(3));
    expect(find.text('Centaurus Mall'), findsOneWidget);
    expect(find.text('3 trips'), findsOneWidget);
  });

  testWidgets('empty offers to book a ride and goes home', (tester) async {
    when(() => bloc.state).thenReturn(
      const RiderDashboardState(status: RiderDashboardStatus.empty),
    );
    await pump(tester);

    expect(find.text('No trips in the last 30 days'), findsOneWidget);
    await tester.tap(find.text('Book a ride'));
    await tester.pumpAndSettle();

    expect(find.text('rider home'), findsOneWidget);
  });

  testWidgets('failure shows the error and retry asks the bloc again', (
    tester,
  ) async {
    when(() => bloc.state).thenReturn(
      const RiderDashboardState(
        status: RiderDashboardStatus.failure,
        failure: ServerFailure(),
      ),
    );
    await pump(tester);

    expect(find.text("We couldn't load your dashboard."), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const RiderDashboardRetryRequested())).called(1);
  });

  for (final dark in [false, true]) {
    testWidgets('success has no overflow at 360dp, 1.3 text, dark=$dark', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        RiderDashboardState(
          status: RiderDashboardStatus.success,
          summary: summary,
        ),
      );
      await pump(tester, dark: dark, textScale: 1.3);

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a quiet week still draws the chart', (tester) async {
    final quiet = RiderSpendSummary(
      spent: 52000,
      trips: 1,
      daily: [
        for (var i = 0; i < 7; i++)
          DailySpend(day: DateTime(2026, 11, 22 + i), amount: 0),
      ],
      topRideType: const RideTypeUsage(rideType: RideType.bike, trips: 1),
    );
    when(() => bloc.state).thenReturn(
      RiderDashboardState(status: RiderDashboardStatus.success, summary: quiet),
    );
    final semantics = tester.ensureSemantics();
    await pump(tester);

    expect(find.byType(DailyBarChart), findsOneWidget);
    expect(find.byType(RiderDestinationRow), findsNothing);
    expect(
      find.bySemanticsLabel(
        RegExp('Spend over the last 7 days: nothing spent'),
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
