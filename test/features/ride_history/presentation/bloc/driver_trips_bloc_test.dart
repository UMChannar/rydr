import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';
import 'package:rydr/features/ride_history/domain/services/trip_date_kind.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_state.dart';

import '../../../../helpers/fake_clock.dart';
import '../../../earnings/earnings_fixtures.dart';

class _MockWatchTrips extends Mock implements WatchDriverTrips {}

void main() {
  const driverId = 'driver-1';
  final nowLocal = DateTime(2026, 11, 28, 15);

  late _MockWatchTrips watchTrips;
  late List<StreamController<Result<List<Ride>>>> feeds;
  late DriverTripsBloc bloc;

  final done = tripOf(
    id: 'done',
    completedAtLocal: DateTime(2026, 11, 28, 10),
    stars: 5,
  );
  final yesterday = tripOf(
    id: 'yesterday',
    completedAtLocal: DateTime(2026, 11, 27, 10),
  );
  final cancelled = tripOf(
    id: 'cancelled',
    status: RideStatus.cancelledByRider,
  );

  setUp(() {
    watchTrips = _MockWatchTrips();
    feeds = [];
    when(() => watchTrips(any())).thenAnswer((_) {
      final feed = StreamController<Result<List<Ride>>>();
      feeds.add(feed);
      return feed.stream;
    });
    bloc = DriverTripsBloc(watchTrips, FakeClock(nowLocal.toUtc()));
  });

  tearDown(() async {
    await bloc.close();
    for (final feed in feeds) {
      await feed.close();
    }
  });

  Future<void> subscribe() async {
    bloc.add(const DriverTripsSubscriptionRequested(driverId));
    await pumpEventQueue();
  }

  test('starts as initial', () {
    expect(bloc.state, const DriverTripsState());
  });

  test('loads, then shows the trips grouped by day', () async {
    await subscribe();
    expect(bloc.state.status, DriverTripsStatus.loading);

    feeds.single.add(Ok([done, yesterday]));
    await pumpEventQueue();

    expect(bloc.state.status, DriverTripsStatus.success);
    expect(bloc.state.days.map((d) => d.kind), [
      TripDateKind.today,
      TripDateKind.yesterday,
    ]);
    expect(bloc.state.days.first.rides, [done]);
  });

  test('no trips at all is empty', () async {
    await subscribe();
    feeds.single.add(const Ok([]));
    await pumpEventQueue();

    expect(bloc.state.status, DriverTripsStatus.empty);
    expect(bloc.state.days, isEmpty);
  });

  test('a failure shows the failure', () async {
    await subscribe();
    feeds.single.add(const Err(ServerFailure()));
    await pumpEventQueue();

    expect(bloc.state.status, DriverTripsStatus.failure);
    expect(bloc.state.failure, const ServerFailure());
  });

  test('the filter narrows the days and is empty per filter', () async {
    await subscribe();
    feeds.single.add(Ok([done, cancelled]));
    await pumpEventQueue();

    bloc.add(const DriverTripsFilterSelected(TripFilter.cancelled));
    await pumpEventQueue();
    expect(bloc.state.filter, TripFilter.cancelled);
    expect(bloc.state.status, DriverTripsStatus.success);
    expect(bloc.state.days.expand((d) => d.rides), [cancelled]);

    feeds.single.add(Ok([done]));
    await pumpEventQueue();
    expect(bloc.state.status, DriverTripsStatus.empty);
    expect(bloc.state.filter, TripFilter.cancelled);

    bloc.add(const DriverTripsFilterSelected(TripFilter.completed));
    await pumpEventQueue();
    expect(bloc.state.status, DriverTripsStatus.success);
  });

  test('retry resubscribes and cancels the first stream', () async {
    await subscribe();
    feeds.single.add(const Err(ServerFailure()));
    await pumpEventQueue();
    expect(feeds.single.hasListener, isTrue);

    bloc.add(const DriverTripsRetryRequested());
    await pumpEventQueue();

    verify(() => watchTrips(driverId)).called(2);
    expect(feeds, hasLength(2));
    expect(feeds.first.hasListener, isFalse);
    expect(feeds.last.hasListener, isTrue);
    expect(bloc.state.status, DriverTripsStatus.loading);

    feeds.last.add(Ok([done]));
    await pumpEventQueue();
    expect(bloc.state.status, DriverTripsStatus.success);
    expect(bloc.state.failure, isNull);
  });

  test('retry before any subscription does nothing', () async {
    bloc.add(const DriverTripsRetryRequested());
    await pumpEventQueue();

    verifyNever(() => watchTrips(any()));
    expect(bloc.state, const DriverTripsState());
  });
}
