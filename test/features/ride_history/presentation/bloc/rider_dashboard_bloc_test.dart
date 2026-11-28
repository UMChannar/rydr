import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_rider_trips.dart';
import 'package:rydr/features/ride_history/domain/services/rider_spend_calculator.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_state.dart';

import '../../../../helpers/fake_clock.dart';
import '../../rider_dashboard_fixtures.dart';

class _MockWatchTrips extends Mock implements WatchRiderTrips {}

void main() {
  const riderId = 'rider-1';
  final nowLocal = DateTime(2026, 11, 28, 15);

  late _MockWatchTrips watchTrips;
  late List<StreamController<Result<List<Ride>>>> feeds;
  late RiderDashboardBloc bloc;

  final done = riderTripOf(
    id: 'done',
    completedAtLocal: DateTime(2026, 11, 28, 10),
  );
  final yesterday = riderTripOf(
    id: 'yesterday',
    completedAtLocal: DateTime(2026, 11, 27, 10),
    tip: 5000,
  );

  setUp(() {
    watchTrips = _MockWatchTrips();
    feeds = [];
    when(() => watchTrips(any())).thenAnswer((_) {
      final feed = StreamController<Result<List<Ride>>>();
      feeds.add(feed);
      return feed.stream;
    });
    bloc = RiderDashboardBloc(
      watchTrips,
      const RiderSpendCalculator(),
      FakeClock(nowLocal.toUtc()),
    );
  });

  tearDown(() async {
    await bloc.close();
    for (final feed in feeds) {
      await feed.close();
    }
  });

  Future<void> subscribe() async {
    bloc.add(const RiderDashboardSubscriptionRequested(riderId));
    await pumpEventQueue();
  }

  test('starts initial', () {
    expect(bloc.state, const RiderDashboardState());
  });

  test('loads, then summarizes the trips', () async {
    await subscribe();
    expect(bloc.state.status, RiderDashboardStatus.loading);

    feeds.single.add(Ok([done, yesterday]));
    await pumpEventQueue();

    expect(bloc.state.status, RiderDashboardStatus.success);
    expect(bloc.state.summary?.trips, 2);
    expect(bloc.state.summary?.spent, 52000 + 57000);
    expect(bloc.state.failure, isNull);
  });

  test('no completed trip in the window is empty', () async {
    await subscribe();
    feeds.single.add(
      Ok([riderTripOf(completedAtLocal: DateTime(2026, 9, 1))]),
    );
    await pumpEventQueue();

    expect(bloc.state.status, RiderDashboardStatus.empty);
    expect(bloc.state.summary?.trips, 0);
  });

  test('an error is a failure', () async {
    await subscribe();
    feeds.single.add(const Err(ServerFailure()));
    await pumpEventQueue();

    expect(bloc.state.status, RiderDashboardStatus.failure);
    expect(bloc.state.failure, const ServerFailure());
  });

  test('a new emission recomputes the summary', () async {
    await subscribe();
    feeds.single.add(Ok([done]));
    await pumpEventQueue();
    expect(bloc.state.summary?.trips, 1);

    feeds.single.add(Ok([done, yesterday]));
    await pumpEventQueue();

    expect(bloc.state.summary?.trips, 2);
    expect(bloc.state.status, RiderDashboardStatus.success);
  });

  test('retry resubscribes and cancels the first stream', () async {
    await subscribe();
    feeds.single.add(const Err(ServerFailure()));
    await pumpEventQueue();
    expect(feeds.single.hasListener, isTrue);

    bloc.add(const RiderDashboardRetryRequested());
    await pumpEventQueue();

    verify(() => watchTrips(riderId)).called(2);
    expect(feeds, hasLength(2));
    expect(feeds.first.hasListener, isFalse);
    expect(feeds.last.hasListener, isTrue);
    expect(bloc.state.status, RiderDashboardStatus.loading);

    feeds.last.add(Ok([done]));
    await pumpEventQueue();
    expect(bloc.state.status, RiderDashboardStatus.success);
    expect(bloc.state.failure, isNull);
  });

  test('retry before any subscription does nothing', () async {
    bloc.add(const RiderDashboardRetryRequested());
    await pumpEventQueue();

    verifyNever(() => watchTrips(any()));
    expect(bloc.state, const RiderDashboardState());
  });
}
