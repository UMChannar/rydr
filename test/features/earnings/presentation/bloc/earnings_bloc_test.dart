import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions_params.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/domain/services/earnings_calculator.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';

import '../../../../helpers/fake_clock.dart';
import '../../earnings_fixtures.dart';

class _MockWatchTrips extends Mock implements WatchDriverTrips {}

class _MockWatchSessions extends Mock implements WatchOnlineSessions {}

class _TickerWithFeed extends Ticker {
  _TickerWithFeed(this.ticks);

  final StreamController<void> ticks;

  @override
  Stream<void> every(Duration interval) => ticks.stream;
}

void main() {
  const driverId = 'driver-1';
  final nowLocal = DateTime(2026, 11, 28, 15);

  late _MockWatchTrips watchTrips;
  late _MockWatchSessions watchSessions;
  late FakeClock clock;
  late StreamController<void> ticks;
  late List<StreamController<Result<List<Ride>>>> tripFeeds;
  late List<StreamController<Result<List<OnlineSession>>>> sessionFeeds;
  late EarningsBloc bloc;

  StreamController<Result<List<Ride>>> tripFeed([int i = 0]) => tripFeeds[i];
  StreamController<Result<List<OnlineSession>>> sessionFeed([int i = 0]) =>
      sessionFeeds[i];

  setUpAll(
    () => registerFallbackValue(
      WatchOnlineSessionsParams(driverId: driverId, since: DateTime.utc(2026)),
    ),
  );

  setUp(() {
    watchTrips = _MockWatchTrips();
    watchSessions = _MockWatchSessions();
    clock = FakeClock(nowLocal.toUtc());
    ticks = StreamController<void>.broadcast();
    tripFeeds = [];
    sessionFeeds = [];
    when(() => watchTrips(any())).thenAnswer((_) {
      final feed = StreamController<Result<List<Ride>>>();
      tripFeeds.add(feed);
      return feed.stream;
    });
    when(() => watchSessions(any())).thenAnswer((_) {
      final feed = StreamController<Result<List<OnlineSession>>>();
      sessionFeeds.add(feed);
      return feed.stream;
    });
    bloc = EarningsBloc(
      watchTrips,
      watchSessions,
      const EarningsCalculator(DriverPayoutCalculator()),
      clock,
      _TickerWithFeed(ticks),
    );
  });

  tearDown(() async {
    await bloc.close();
    await ticks.close();
    for (final feed in [...tripFeeds, ...sessionFeeds]) {
      await feed.close();
    }
  });

  final trips = [
    tripOf(id: 'a', completedAtLocal: DateTime(2026, 11, 28, 10), stars: 5),
    tripOf(
      id: 'b',
      completedAtLocal: DateTime(2026, 11, 26, 10),
      tip: 5000,
      stars: 4,
    ),
    tripOf(
      id: 'c',
      status: RideStatus.cancelledByRider,
      completedAtLocal: DateTime(2026, 11, 27, 10),
    ),
  ];

  Future<void> subscribe() async {
    bloc.add(const EarningsSubscriptionRequested(driverId));
    await pumpEventQueue();
  }

  test('starts empty and idle', () {
    expect(bloc.state, const EarningsState());
    expect(bloc.state.hasData, isFalse);
  });

  test('loads, then combines trips and sessions into the figures', () async {
    final states = <EarningsState>[];
    final sub = bloc.stream.listen(states.add);
    await subscribe();
    expect(states.single.status, EarningsStatus.loading);

    sessionFeed().add(
      Ok([sessionOf(DateTime(2026, 11, 28, 13), null)]),
    );
    await pumpEventQueue();
    expect(
      bloc.state.status,
      EarningsStatus.loading,
      reason: 'nothing to show until the trips arrive',
    );

    tripFeed().add(Ok(trips));
    await pumpEventQueue();

    final state = bloc.state;
    expect(state.status, EarningsStatus.success);
    expect(state.today.trips, 1);
    expect(state.today.earnings, 44200);
    expect(state.today.online, const Duration(hours: 2));
    expect(state.week.trips, 2);
    expect(state.week.earnings, 44200 + 44200 + 5000);
    expect(state.daily, hasLength(7));
    expect(state.daily.last.earnings, 44200);
    expect(state.rating, 4.5);
    expect(state.recentTrips.map((t) => t.id), ['a', 'b']);
    expect(state.failure, isNull);
    await sub.cancel();
  });

  test('no completed trip in 7 days is the empty status', () async {
    await subscribe();
    sessionFeed().add(const Ok([]));
    tripFeed().add(
      Ok([
        trips.last,
        tripOf(id: 'old', completedAtLocal: DateTime(2026, 11, 1)),
      ]),
    );
    await pumpEventQueue();

    expect(bloc.state.status, EarningsStatus.empty);
    expect(bloc.state.hasData, isTrue);
    expect(bloc.state.week.trips, 0);
    expect(bloc.state.rating, isNull);
  });

  test('a tick recomputes the open session up to the new now', () async {
    await subscribe();
    sessionFeed().add(Ok([sessionOf(DateTime(2026, 11, 28, 14), null)]));
    tripFeed().add(Ok(trips));
    await pumpEventQueue();
    expect(bloc.state.today.online, const Duration(hours: 1));

    clock.advance(const Duration(minutes: 1));
    ticks.add(null);
    await pumpEventQueue();

    expect(bloc.state.today.online, const Duration(hours: 1, minutes: 1));
  });

  test('a new trip or session updates the figures', () async {
    await subscribe();
    sessionFeed().add(const Ok([]));
    tripFeed().add(Ok(trips));
    await pumpEventQueue();
    expect(bloc.state.today.trips, 1);

    tripFeed().add(
      Ok([
        tripOf(id: 'n', completedAtLocal: DateTime(2026, 11, 28, 14)),
        ...trips,
      ]),
    );
    await pumpEventQueue();

    expect(bloc.state.today.trips, 2);
    expect(bloc.state.recentTrips.first.id, 'n');
  });

  test('selecting a period changes the selected summary only', () async {
    await subscribe();
    sessionFeed().add(const Ok([]));
    tripFeed().add(Ok(trips));
    await pumpEventQueue();
    final before = bloc.state;

    bloc.add(const EarningsPeriodSelected(EarningsPeriod.last7Days));
    await pumpEventQueue();

    expect(bloc.state.period, EarningsPeriod.last7Days);
    expect(bloc.state.selected, before.week);
    expect(bloc.state.today, before.today);
  });

  test('refresh resubscribes and releases the first streams', () async {
    await subscribe();
    sessionFeed().add(const Ok([]));
    tripFeed().add(Ok(trips));
    await pumpEventQueue();
    expect(tripFeed().hasListener, isTrue);
    expect(sessionFeed().hasListener, isTrue);

    bloc.add(const EarningsRefreshRequested());
    await pumpEventQueue();

    verify(() => watchTrips(driverId)).called(2);
    expect(tripFeeds, hasLength(2));
    expect(tripFeed().hasListener, isFalse);
    expect(sessionFeed().hasListener, isFalse);
    expect(tripFeed(1).hasListener, isTrue);
    expect(sessionFeed(1).hasListener, isTrue);
    expect(
      bloc.state.status,
      EarningsStatus.success,
      reason: 'no loader flash',
    );

    tripFeed(1).add(Ok([tripOf(completedAtLocal: DateTime(2026, 11, 28, 14))]));
    await pumpEventQueue();
    expect(bloc.state.today.trips, 1);
  });

  test('refresh before any subscription does nothing', () async {
    bloc.add(const EarningsRefreshRequested());
    await pumpEventQueue();

    verifyNever(() => watchTrips(any()));
    expect(bloc.state, const EarningsState());
  });

  test('a failing trips stream shows a failure, and recovers', () async {
    await subscribe();
    sessionFeed().add(const Ok([]));
    tripFeed().add(const Err(ServerFailure()));
    await pumpEventQueue();

    expect(bloc.state.status, EarningsStatus.failure);
    expect(bloc.state.failure, const ServerFailure());
    expect(bloc.state.hasData, isFalse);

    tripFeed().add(Ok(trips));
    await pumpEventQueue();
    expect(bloc.state.status, EarningsStatus.success);
    expect(bloc.state.failure, isNull);
  });

  test('a failing sessions stream shows a failure too', () async {
    await subscribe();
    tripFeed().add(Ok(trips));
    sessionFeed().add(const Err(CacheFailure()));
    await pumpEventQueue();

    expect(bloc.state.status, EarningsStatus.failure);
    expect(bloc.state.failure, const CacheFailure());

    ticks.add(null);
    await pumpEventQueue();
    expect(
      bloc.state.status,
      EarningsStatus.failure,
      reason: 'a tick must not hide the failure',
    );
  });

  test('sessions are requested from the start of the 7 day window', () async {
    await subscribe();

    final params =
        verify(() => watchSessions(captureAny())).captured.single
            as WatchOnlineSessionsParams;
    expect(params.driverId, driverId);
    expect(params.since, DateTime(2026, 11, 22));
  });
}
