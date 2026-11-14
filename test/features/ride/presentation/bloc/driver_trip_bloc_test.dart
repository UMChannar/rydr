import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/domain/usecases/complete_trip.dart';
import 'package:rydr/features/ride/domain/usecases/head_to_pickup.dart';
import 'package:rydr/features/ride/domain/usecases/mark_driver_arrived.dart';
import 'package:rydr/features/ride/domain/usecases/start_trip.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

import '../../ride_fixtures.dart';

class _MockWatchRide extends Mock implements WatchRide {}

class _MockHeadToPickup extends Mock implements HeadToPickup {}

class _MockMarkDriverArrived extends Mock implements MarkDriverArrived {}

class _MockStartTrip extends Mock implements StartTrip {}

class _MockCompleteTrip extends Mock implements CompleteTrip {}

Ride rideWith(RideStatus status) => Ride(
  id: sampleRideId,
  riderId: sampleRide.riderId,
  status: status,
  driverId: 'driver-1',
  pickup: sampleRide.pickup,
  dropoff: sampleRide.dropoff,
  rideType: sampleRide.rideType,
  route: sampleRide.route,
  fare: sampleRide.fare,
  paymentMethod: sampleRide.paymentMethod,
  requestedAt: sampleRide.requestedAt,
);

void main() {
  late _MockWatchRide watchRide;
  late _MockHeadToPickup head;
  late _MockMarkDriverArrived arrived;
  late _MockStartTrip start;
  late _MockCompleteTrip complete;
  late StreamController<Result<Ride?>> feed;
  late DriverTripBloc bloc;
  const subscribe = DriverTripSubscriptionRequested(sampleRideId);

  setUp(() {
    watchRide = _MockWatchRide();
    head = _MockHeadToPickup();
    arrived = _MockMarkDriverArrived();
    start = _MockStartTrip();
    complete = _MockCompleteTrip();
    feed = StreamController<Result<Ride?>>();
    when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);
    when(() => head(sampleRideId)).thenAnswer(
      (_) async => Ok(rideWith(RideStatus.driverArriving)),
    );
    bloc = DriverTripBloc(
      watchRide,
      head,
      arrived,
      start,
      complete,
      const DriverPayoutCalculator(),
    );
  });

  tearDown(() async {
    await bloc.close();
    await feed.close();
  });

  Future<void> emitRide(RideStatus status) async {
    feed.add(Ok(rideWith(status)));
    await pumpEventQueue();
  }

  Future<void> open(RideStatus status) async {
    bloc.add(subscribe);
    await pumpEventQueue();
    await emitRide(status);
  }

  test('starts empty and shows loading while subscribing', () async {
    expect(bloc.state, const DriverTripState());

    bloc.add(subscribe);
    await pumpEventQueue();

    expect(bloc.state.status, RideViewStatus.loading);
    verify(() => watchRide(sampleRideId)).called(1);
  });

  test('shows the ride from the stream', () async {
    await open(RideStatus.driverArriving);

    expect(bloc.state.status, RideViewStatus.success);
    expect(bloc.state.ride, rideWith(RideStatus.driverArriving));
    expect(bloc.state.payout, isNull);
  });

  test('no ride with that id is empty', () async {
    bloc.add(subscribe);
    await pumpEventQueue();

    feed.add(const Ok(null));
    await pumpEventQueue();

    expect(bloc.state.status, RideViewStatus.empty);
    expect(bloc.state.ride, isNull);
  });

  test('a stream failure is a failure state that a retry clears', () async {
    bloc.add(subscribe);
    await pumpEventQueue();

    feed.add(const Err(NetworkFailure()));
    await pumpEventQueue();
    expect(bloc.state.status, RideViewStatus.failure);
    expect(bloc.state.failure, const NetworkFailure());

    feed = StreamController<Result<Ride?>>();
    when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);
    bloc.add(subscribe);
    await pumpEventQueue();
    await emitRide(RideStatus.driverArriving);

    expect(bloc.state.status, RideViewStatus.success);
    expect(bloc.state.failure, isNull);
  });

  group('heading to the pickup', () {
    test(
      'an accepted ride sets off once, however often it is repeated',
      () async {
        await open(RideStatus.accepted);
        await emitRide(RideStatus.accepted);
        await emitRide(RideStatus.accepted);

        verify(() => head(sampleRideId)).called(1);
      },
    );

    test('a ride past accepted does not set off', () async {
      await open(RideStatus.driverArriving);

      verifyNever(() => head(any()));
    });

    test('a race lost to another writer is ignored', () async {
      when(() => head(sampleRideId)).thenAnswer(
        (_) async => const Err(ValidationFailure('Invalid move')),
      );

      await open(RideStatus.accepted);

      expect(bloc.state.action, RideActionStatus.idle);
      expect(bloc.state.actionFailure, isNull);
    });

    test(
      'a failure is reported and tried again on the next accepted',
      () async {
        when(() => head(sampleRideId)).thenAnswer(
          (_) async => const Err(NetworkFailure()),
        );
        await open(RideStatus.accepted);

        expect(bloc.state.action, RideActionStatus.failure);
        expect(bloc.state.actionFailure, const NetworkFailure());

        await emitRide(RideStatus.accepted);

        verify(() => head(sampleRideId)).called(2);
      },
    );

    test(
      'an explicit retry after a failure sets off when the stream is quiet',
      () async {
        var attempts = 0;
        when(() => head(sampleRideId)).thenAnswer((_) async {
          attempts++;
          return attempts == 1
              ? const Err(NetworkFailure())
              : Ok(rideWith(RideStatus.driverArriving));
        });
        await open(RideStatus.accepted);
        expect(bloc.state.action, RideActionStatus.failure);
        expect(bloc.state.actionFailureId, 1);

        bloc.add(const DriverTripHeadingRequested());
        await pumpEventQueue();

        verify(() => head(sampleRideId)).called(2);
        expect(bloc.state.action, RideActionStatus.idle);
        await emitRide(RideStatus.driverArriving);
        expect(bloc.state.ride!.status, RideStatus.driverArriving);
      },
    );

    test('each failure counts, even the same one twice', () async {
      when(() => head(sampleRideId)).thenAnswer(
        (_) async => const Err(NetworkFailure()),
      );
      await open(RideStatus.accepted);
      bloc.add(const DriverTripHeadingRequested());
      await pumpEventQueue();

      expect(bloc.state.actionFailureId, 2);
    });

    test('a result that arrives after a resubscribe sets off again', () async {
      final first = Completer<Result<Ride>>();
      var calls = 0;
      when(() => head(sampleRideId)).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.future
            : Future.value(Ok(rideWith(RideStatus.driverArriving)));
      });
      await open(RideStatus.accepted);

      feed = StreamController<Result<Ride?>>();
      when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);
      bloc.add(subscribe);
      await pumpEventQueue();
      await emitRide(RideStatus.accepted);
      first.complete(const Err(NetworkFailure()));
      await pumpEventQueue();

      verify(() => head(sampleRideId)).called(2);
      expect(bloc.state.action, RideActionStatus.idle);
    });

    test('a resubscribe sets off again for a still accepted ride', () async {
      await open(RideStatus.accepted);
      feed = StreamController<Result<Ride?>>();
      when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);

      bloc.add(subscribe);
      await pumpEventQueue();
      await emitRide(RideStatus.accepted);

      verify(() => head(sampleRideId)).called(2);
    });
  });

  group('commands', () {
    final commands = <(String, DriverTripEvent, RideStatus, RideStatus)>[
      (
        'arrival',
        const DriverArrivalConfirmed(),
        RideStatus.driverArriving,
        RideStatus.driverArrived,
      ),
      (
        'start',
        const TripStartConfirmed(),
        RideStatus.driverArrived,
        RideStatus.inProgress,
      ),
      (
        'completion',
        const TripCompletionConfirmed(),
        RideStatus.inProgress,
        RideStatus.completed,
      ),
    ];

    void stubCommand(RideStatus from, Future<Result<Ride>> Function() answer) {
      switch (from) {
        case RideStatus.driverArriving:
          when(() => arrived(sampleRideId)).thenAnswer((_) => answer());
        case RideStatus.driverArrived:
          when(() => start(sampleRideId)).thenAnswer((_) => answer());
        default:
          when(() => complete(sampleRideId)).thenAnswer((_) => answer());
      }
    }

    void verifyCommand(RideStatus from, {required int times}) {
      switch (from) {
        case RideStatus.driverArriving:
          verify(() => arrived(sampleRideId)).called(times);
        case RideStatus.driverArrived:
          verify(() => start(sampleRideId)).called(times);
        default:
          verify(() => complete(sampleRideId)).called(times);
      }
    }

    for (final (name, event, from, to) in commands) {
      test(
        '$name submits, then is idle and leaves the ride to the stream',
        () async {
          stubCommand(from, () async => Ok(rideWith(to)));
          final states = <DriverTripState>[];
          await open(from);
          final subscription = bloc.stream.listen(states.add);

          bloc.add(event);
          await pumpEventQueue();
          await subscription.cancel();

          expect(
            [for (final s in states) s.action],
            [
              RideActionStatus.submitting,
              RideActionStatus.idle,
            ],
          );
          expect(states.last.ride!.status, from);
          verifyCommand(from, times: 1);
        },
      );

      test('$name failure is kept for the screen', () async {
        stubCommand(from, () async => const Err(NetworkFailure()));
        await open(from);

        bloc.add(event);
        await pumpEventQueue();

        expect(bloc.state.action, RideActionStatus.failure);
        expect(bloc.state.actionFailure, const NetworkFailure());
      });

      test('$name is ignored unless the ride is ${from.name}', () async {
        stubCommand(from, () async => Ok(rideWith(to)));
        await open(RideStatus.requested);

        bloc.add(event);
        await pumpEventQueue();

        verifyNever(() => arrived(any()));
        verifyNever(() => start(any()));
        verifyNever(() => complete(any()));
        expect(bloc.state.action, RideActionStatus.idle);
      });

      test('$name tapped twice runs once', () async {
        final completer = Completer<Result<Ride>>();
        stubCommand(from, () => completer.future);
        await open(from);

        bloc
          ..add(event)
          ..add(event);
        await pumpEventQueue();
        completer.complete(Ok(rideWith(to)));
        await pumpEventQueue();

        verifyCommand(from, times: 1);
        expect(bloc.state.action, RideActionStatus.idle);
      });

      test('$name finishing after a resubscribe is ignored', () async {
        final completer = Completer<Result<Ride>>();
        stubCommand(from, () => completer.future);
        await open(from);
        bloc.add(event);
        await pumpEventQueue();
        expect(bloc.state.action, RideActionStatus.submitting);

        feed = StreamController<Result<Ride?>>();
        when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);
        bloc.add(subscribe);
        await pumpEventQueue();
        expect(bloc.state.action, RideActionStatus.idle);

        final states = <DriverTripState>[];
        final subscription = bloc.stream.listen(states.add);
        completer.complete(const Err(NetworkFailure()));
        await pumpEventQueue();
        await subscription.cancel();

        expect(states, isEmpty);
        expect(bloc.state.actionFailure, isNull);
      });
    }
  });

  group('the finished ride', () {
    test('completed carries the payout split', () async {
      await open(RideStatus.completed);

      final fare = sampleRide.fare.total;
      final payout = const DriverPayoutCalculator().split(fare);
      expect(bloc.state.payout, payout);
      expect(payout.fare, fare);
      expect(payout.commission + payout.earnings, fare);
    });

    test('cancelledByRider reaches the screen as a status', () async {
      await open(RideStatus.driverArriving);

      await emitRide(RideStatus.cancelledByRider);

      expect(bloc.state.ride!.status, RideStatus.cancelledByRider);
      expect(bloc.state.payout, isNull);
    });
  });

  test('closing leaves nothing running', () async {
    await open(RideStatus.driverArriving);

    await bloc.close();

    expect(bloc.isClosed, isTrue);
    expect(feed.hasListener, isFalse);
  });
}
