import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/ticker.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride_params.dart';
import 'package:rydr/features/ride/domain/usecases/watch_open_ride_requests.dart';

import '../../../booking/booking_fixtures.dart';
import '../../../ride/ride_fixtures.dart';

class _MockWatch extends Mock implements WatchOpenRideRequests {}

class _MockAccept extends Mock implements AcceptRide {}

/// Every countdown is a stream the test pushes seconds into.
class _FakeTicker extends Ticker {
  _FakeTicker();

  final started = <StreamController<int>>[];

  @override
  Stream<int> countdown(
    int from, {
    Duration interval = const Duration(seconds: 1),
  }) {
    final controller = StreamController<int>();
    started.add(controller);
    return controller.stream;
  }

  StreamController<int> get latest => started.last;
}

class _RecordingBloc extends IncomingRequestBloc {
  _RecordingBloc(super.watch, super.accept, super.ticker, this._record);

  final void Function(Object) _record;

  @override
  void onError(Object error, StackTrace stackTrace) {
    _record(error);
    super.onError(error, stackTrace);
  }
}

Ride ride(String id) => Ride(
  id: id,
  riderId: sampleRide.riderId,
  status: sampleRide.status,
  pickup: sampleRide.pickup,
  dropoff: sampleRide.dropoff,
  rideType: sampleRide.rideType,
  route: sampleRide.route,
  fare: sampleRide.fare,
  paymentMethod: sampleRide.paymentMethod,
  requestedAt: sampleRide.requestedAt,
);

void main() {
  const query = OpenRideRequestsQuery(
    center: blueArea,
    rideType: RideType.economy,
  );
  final a = ride('a');
  final b = ride('b');
  late _MockWatch watch;
  late _MockAccept accept;
  late _FakeTicker ticker;
  late StreamController<Result<List<Ride>>> feed;

  setUpAll(
    () => registerFallbackValue(
      const AcceptRideParams(rideId: 'a', driverId: 'd'),
    ),
  );

  setUp(() {
    watch = _MockWatch();
    accept = _MockAccept();
    ticker = _FakeTicker();
    feed = StreamController<Result<List<Ride>>>();
    when(() => watch(query)).thenAnswer((_) => feed.stream);
  });

  tearDown(() => unawaited(feed.close()));

  IncomingRequestBloc build() => IncomingRequestBloc(watch, accept, ticker);

  Future<void> settle() => pumpEventQueue();

  Future<void> start(IncomingRequestBloc bloc, List<Ride> open) async {
    bloc.add(const IncomingRequestsWatched(query, 'driver-1'));
    await settle();
    feed.add(Ok(open));
    await settle();
  }

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'shows the first open request with a full countdown',
    build: build,
    act: (bloc) => start(bloc, [a, b]),
    verify: (bloc) {
      expect(bloc.state.status, IncomingRequestStatus.watching);
      expect(bloc.state.current, a);
      expect(bloc.state.secondsLeft, 15);
      expect(bloc.state.open, [a, b]);
      expect(bloc.state.pickupDistanceMeters, isNotNull);
      expect(ticker.started, hasLength(1));
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'nothing is shown while no request is open',
    build: build,
    act: (bloc) => start(bloc, []),
    verify: (bloc) {
      expect(bloc.state.current, isNull);
      expect(bloc.state.pickupDistanceMeters, isNull);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'the countdown updates the seconds left',
    build: build,
    act: (bloc) async {
      await start(bloc, [a]);
      ticker.latest.add(14);
      await settle();
      ticker.latest.add(13);
      await settle();
    },
    verify: (bloc) => expect(bloc.state.secondsLeft, 13),
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a finished countdown declines with a timed out notice and shows the next',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      ticker.latest.add(0);
      await ticker.latest.close();
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.secondsLeft, 15);
      expect(bloc.state.declinedIds, {'a'});
      expect(bloc.state.notice, IncomingRequestNotice.timedOut);
      expect(bloc.state.noticeId, 1);
      expect(ticker.started, hasLength(2));
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'declining shows the next request and the declined one never returns',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestDeclined());
      await settle();
      feed.add(Ok([a, b]));
      await settle();
      bloc.add(const IncomingRequestDeclined());
      await settle();
      feed.add(Ok([a, b]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, isNull);
      expect(bloc.state.declinedIds, {'a', 'b'});
      expect(bloc.state.notice, isNull);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'accepting stores the ride and no new request appears while accepted',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer((_) async => Ok(a)),
    act: (bloc) async {
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(Ok([b]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.acceptedRideId, 'a');
      expect(bloc.state.current, isNull);
      expect(bloc.state.action, IncomingRequestAction.idle);
      expect(bloc.state.notice, isNull);
      verify(
        () => accept(
          const AcceptRideParams(rideId: 'a', driverId: 'driver-1'),
        ),
      ).called(1);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'the trip ending resumes with the next open request',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer((_) async => Ok(a)),
    act: (bloc) async {
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(Ok([b]));
      await settle();
      expect(bloc.state.current, isNull);
      expect(bloc.state.acceptedRideId, 'a');
      bloc.add(const IncomingRequestTripEnded());
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.acceptedRideId, isNull);
      expect(bloc.state.current, b);
      expect(bloc.state.secondsLeft, 15);
      expect(ticker.started, hasLength(2));
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'the trip ending with nothing open leaves the driver watching',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer((_) async => Ok(a)),
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(const Ok([]));
      await settle();
      bloc.add(const IncomingRequestTripEnded());
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.acceptedRideId, isNull);
      expect(bloc.state.current, isNull);
      expect(bloc.state.status, IncomingRequestStatus.watching);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'the trip ending without an accepted ride changes nothing',
    build: build,
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestTripEnded());
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, a);
      expect(ticker.started, hasLength(1));
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a validation failure means the request is gone, and the next is shown',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer(
      (_) async => const Err(ValidationFailure('taken')),
    ),
    act: (bloc) async {
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.notice, IncomingRequestNotice.unavailable);
      expect(bloc.state.current, b);
      expect(bloc.state.declinedIds, {'a'});
      expect(bloc.state.acceptedRideId, isNull);
      expect(bloc.state.action, IncomingRequestAction.idle);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'any other failure keeps the request and reports the failure',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer(
      (_) async => const Err(NetworkFailure()),
    ),
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, a);
      expect(bloc.state.actionFailure, const NetworkFailure());
      expect(bloc.state.action, IncomingRequestAction.idle);
      expect(bloc.state.notice, isNull);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a request that vanishes from the feed is reported as unavailable',
    build: build,
    act: (bloc) async {
      await start(bloc, [a]);
      feed.add(const Ok([]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, isNull);
      expect(bloc.state.notice, IncomingRequestNotice.unavailable);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a vanished request is replaced by the next open one',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      feed.add(Ok([b]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.notice, IncomingRequestNotice.unavailable);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'our own accept leaving the feed is not reported as unavailable',
    build: build,
    setUp: () {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      addTearDown(() => reply.complete(Ok(a)));
    },
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(const Ok([]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.action, IncomingRequestAction.submitting);
      expect(bloc.state.current, a);
      expect(bloc.state.notice, isNull);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a feed update after our accept does not bring the request back',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer((_) async => Ok(a)),
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(Ok([a]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, isNull);
      expect(bloc.state.acceptedRideId, 'a');
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'accepting at 1 s blocks the auto-decline',
    build: build,
    setUp: () {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      addTearDown(() => reply.complete(Ok(a)));
    },
    act: (bloc) async {
      await start(bloc, [a, b]);
      ticker.latest.add(1);
      await settle();
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      ticker.latest.add(0);
      await ticker.latest.close();
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, a);
      expect(bloc.state.declinedIds, isEmpty);
      expect(bloc.state.action, IncomingRequestAction.submitting);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a failed accept after the countdown ended declines the request',
    build: build,
    act: (bloc) async {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      ticker.latest.add(0);
      await ticker.latest.close();
      await settle();
      reply.complete(const Err(NetworkFailure()));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.declinedIds, {'a'});
      expect(bloc.state.notice, IncomingRequestNotice.timedOut);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'accepting a request that is no longer on screen is ignored',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      ticker.latest.add(0);
      await ticker.latest.close();
      await settle();
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.action, IncomingRequestAction.idle);
      expect(bloc.state.acceptedRideId, isNull);
      verifyNever(() => accept(any()));
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'declining a request that is no longer on screen is ignored',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      feed.add(Ok([b]));
      await settle();
      bloc.add(const IncomingRequestDeclined(rideId: 'a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.declinedIds, isEmpty);
      expect(bloc.state.notice, IncomingRequestNotice.unavailable);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a stale countdown cannot decline a newer request',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      feed.add(Ok([b]));
      await settle();
      bloc.add(const IncomingRequestDeclined(timedOut: true, rideId: 'a'));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.current, b);
      expect(bloc.state.declinedIds, isEmpty);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'the countdown of a replaced request is cancelled',
    build: build,
    act: (bloc) async {
      await start(bloc, [a, b]);
      final first = ticker.latest;
      feed.add(Ok([b]));
      await settle();
      expect(ticker.started, hasLength(2));
      expect(first.hasListener, isFalse);
    },
    verify: (bloc) => expect(bloc.state.current, b),
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'stopping clears the request, the feed and the accepted ride',
    build: build,
    setUp: () => when(() => accept(any())).thenAnswer((_) async => Ok(a)),
    act: (bloc) async {
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      bloc.add(const IncomingRequestsStopped());
      await settle();
      feed.add(Ok([b]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.status, IncomingRequestStatus.idle);
      expect(bloc.state.current, isNull);
      expect(bloc.state.open, isEmpty);
      expect(bloc.state.acceptedRideId, isNull);
      expect(feed.hasListener, isFalse);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'an accept that finishes after stopping does not mark the ride accepted',
    build: build,
    act: (bloc) async {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      bloc.add(const IncomingRequestsStopped());
      await settle();
      reply.complete(Ok(a));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.status, IncomingRequestStatus.idle);
      expect(bloc.state.acceptedRideId, isNull);
      expect(bloc.state.current, isNull);
      expect(bloc.state.action, IncomingRequestAction.idle);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'an accept that succeeds after the feed errors is kept',
    build: build,
    act: (bloc) async {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(const Err(NetworkFailure()));
      await settle();
      expect(bloc.state.status, IncomingRequestStatus.failure);
      reply.complete(Ok(a));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.acceptedRideId, 'a');
      expect(bloc.state.current, isNull);
      expect(bloc.state.action, IncomingRequestAction.idle);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'an accept the server rejects after the feed errors is unavailable',
    build: build,
    act: (bloc) async {
      final reply = Completer<Result<Ride>>();
      when(() => accept(any())).thenAnswer((_) => reply.future);
      await start(bloc, [a, b]);
      bloc.add(const IncomingRequestAccepted(rideId: 'a'));
      await settle();
      feed.add(const Err(NetworkFailure()));
      await settle();
      reply.complete(const Err(ValidationFailure('taken')));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.acceptedRideId, isNull);
      expect(bloc.state.notice, IncomingRequestNotice.unavailable);
      expect(bloc.state.declinedIds, contains('a'));
      expect(bloc.state.action, IncomingRequestAction.idle);
    },
  );

  test('an accept that finishes after close does not add events', () async {
    final errors = <Object>[];
    final bloc = _RecordingBloc(watch, accept, ticker, errors.add);
    final reply = Completer<Result<Ride>>();
    when(() => accept(any())).thenAnswer((_) => reply.future);
    await start(bloc, [a, b]);
    bloc.add(const IncomingRequestAccepted(rideId: 'a'));
    await settle();

    await bloc.close();
    reply.complete(const Err(ValidationFailure('taken')));
    await settle();

    expect(errors, isEmpty);
  });

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'watching again after stopping shows requests again',
    build: build,
    act: (bloc) async {
      await start(bloc, [a]);
      bloc.add(const IncomingRequestsStopped());
      await settle();
      feed.close();
      feed = StreamController<Result<List<Ride>>>();
      when(() => watch(query)).thenAnswer((_) => feed.stream);
      await start(bloc, [a]);
    },
    verify: (bloc) => expect(bloc.state.current, a),
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'a feed error sets the failure and the next update recovers',
    build: build,
    act: (bloc) async {
      bloc.add(const IncomingRequestsWatched(query, 'driver-1'));
      await settle();
      feed.add(const Err(NetworkFailure()));
      await settle();
      expect(bloc.state.status, IncomingRequestStatus.failure);
      expect(bloc.state.failure, const NetworkFailure());
      feed.add(Ok([a]));
      await settle();
    },
    verify: (bloc) {
      expect(bloc.state.status, IncomingRequestStatus.watching);
      expect(bloc.state.failure, isNull);
      expect(bloc.state.current, a);
    },
  );

  blocTest<IncomingRequestBloc, IncomingRequestState>(
    'accept and decline do nothing without a request',
    build: build,
    act: (bloc) async {
      bloc
        ..add(const IncomingRequestAccepted(rideId: 'a'))
        ..add(const IncomingRequestDeclined());
      await settle();
    },
    expect: () => <IncomingRequestState>[],
    verify: (_) => verifyNever(() => accept(any())),
  );

  test('toString hides ids and trips', () {
    expect(
      const IncomingRequestsWatched(query, 'driver-1').toString(),
      'IncomingRequestsWatched(redacted)',
    );
    expect(
      const IncomingRequestCountdownStarted('a').toString(),
      'IncomingRequestCountdownStarted(redacted)',
    );
    expect(
      IncomingRequestState(open: [a], declinedIds: const {'a'}).toString(),
      'IncomingRequestState(idle, open: 1)',
    );
  });
}
