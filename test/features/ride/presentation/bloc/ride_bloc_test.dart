import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/usecases/cancel_ride.dart';
import 'package:rydr/features/ride/domain/usecases/expire_ride_request.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

import '../../ride_fixtures.dart';

class _MockWatchRide extends Mock implements WatchRide {}

class _MockCancelRide extends Mock implements CancelRide {}

class _MockExpireRideRequest extends Mock implements ExpireRideRequest {}

class _MockRequestRide extends Mock implements RequestRide {}

class _MockClock extends Mock implements Clock {}

Ride rideWith(RideStatus status, {String id = sampleRideId}) => Ride(
  id: id,
  riderId: sampleRide.riderId,
  status: status,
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
  late _MockCancelRide cancelRide;
  late _MockExpireRideRequest expire;
  late _MockRequestRide requestRide;
  late _MockClock clock;
  const subscribe = RideSubscriptionRequested(sampleRideId);
  final noDriver = rideWith(RideStatus.noDriverFound);

  setUpAll(() {
    registerFallbackValue(sampleRequest);
    registerFallbackValue(
      const CancelRideParams(rideId: sampleRideId, reason: CancelReason.other),
    );
  });
  setUp(() {
    watchRide = _MockWatchRide();
    cancelRide = _MockCancelRide();
    expire = _MockExpireRideRequest();
    requestRide = _MockRequestRide();
    clock = _MockClock();
    when(() => clock.now()).thenReturn(sampleRide.requestedAt);
  });
  RideBloc build() =>
      RideBloc(watchRide, cancelRide, expire, requestRide, clock);
  void stub(List<Result<Ride?>> results) =>
      when(() => watchRide(sampleRideId))
          .thenAnswer((_) => Stream.fromIterable(results));

  blocTest<RideBloc, RideState>(
    'an accepted ride can be cancelled',
    setUp: () => when(() => cancelRide(any())).thenAnswer(
      (_) async => Ok(rideWith(RideStatus.cancelledByRider)),
    ),
    build: build,
    seed: () => RideState(
      status: RideViewStatus.success,
      ride: rideWith(RideStatus.accepted),
    ),
    act: (bloc) =>
        bloc.add(const RideCancelRequested(CancelReason.plansChanged)),
    expect: () => [
      RideState(
        status: RideViewStatus.success,
        ride: rideWith(RideStatus.accepted),
        action: RideActionStatus.submitting,
      ),
      RideState(
        status: RideViewStatus.success,
        ride: rideWith(RideStatus.accepted),
      ),
    ],
    verify: (_) => verify(() => cancelRide(any())).called(1),
  );
  blocTest<RideBloc, RideState>(
    'a ride gives success',
    setUp: () => stub([Ok(sampleRide)]),
    build: build,
    act: (bloc) => bloc.add(subscribe),
    expect: () => [
      const RideState(status: RideViewStatus.loading),
      RideState(status: RideViewStatus.success, ride: sampleRide),
    ],
  );
  blocTest<RideBloc, RideState>(
    'no such ride gives empty',
    setUp: () => stub([const Ok(null)]),
    build: build,
    act: (bloc) => bloc.add(subscribe),
    expect: () => const [
      RideState(status: RideViewStatus.loading),
      RideState(status: RideViewStatus.empty),
    ],
  );
  blocTest<RideBloc, RideState>(
    'a disappearing ride is cleared',
    setUp: () => stub([Ok(sampleRide), const Ok(null)]),
    build: build,
    act: (bloc) => bloc.add(subscribe),
    skip: 2,
    expect: () => const [RideState(status: RideViewStatus.empty)],
  );
  blocTest<RideBloc, RideState>(
    'watch failure preserves last ride',
    setUp: () => stub([Ok(sampleRide), const Err(ServerFailure())]),
    build: build,
    act: (bloc) => bloc.add(subscribe),
    skip: 2,
    expect: () => [
      RideState(
        status: RideViewStatus.failure,
        ride: sampleRide,
        failure: const ServerFailure(),
      ),
    ],
  );
  for (final fails in [false, true]) {
    blocTest<RideBloc, RideState>(
      'cancel fails=$fails',
      setUp: () => when(() => cancelRide(any())).thenAnswer(
        (_) async => fails
            ? const Err(ServerFailure())
            : Ok(rideWith(RideStatus.cancelledByRider)),
      ),
      build: build,
      seed: () => RideState(status: RideViewStatus.success, ride: sampleRide),
      act: (bloc) =>
          bloc.add(const RideCancelRequested(CancelReason.plansChanged)),
      expect: () => [
        RideState(
          status: RideViewStatus.success,
          ride: sampleRide,
          action: RideActionStatus.submitting,
        ),
        RideState(
          status: RideViewStatus.success,
          ride: sampleRide,
          action: fails ? RideActionStatus.failure : RideActionStatus.idle,
          actionFailure: fails ? const ServerFailure() : null,
        ),
      ],
      verify: (_) => verify(
        () => cancelRide(
          const CancelRideParams(
            rideId: sampleRideId,
            reason: CancelReason.plansChanged,
          ),
        ),
      ).called(1),
    );
    blocTest<RideBloc, RideState>(
      'retry fails=$fails',
      setUp: () => when(() => requestRide(any())).thenAnswer(
        (_) async => fails
            ? const Err(ServerFailure())
            : Ok(rideWith(RideStatus.requested, id: 'new')),
      ),
      build: build,
      seed: () => RideState(status: RideViewStatus.success, ride: noDriver),
      act: (bloc) => bloc.add(const RideRetryRequested()),
      expect: () => [
        RideState(
          status: RideViewStatus.success,
          ride: noDriver,
          action: RideActionStatus.submitting,
        ),
        RideState(
          status: RideViewStatus.success,
          ride: noDriver,
          action: fails ? RideActionStatus.failure : RideActionStatus.idle,
          actionFailure: fails ? const ServerFailure() : null,
          retriedRideId: fails ? null : 'new',
        ),
      ],
      verify: (_) => verify(() => requestRide(sampleRequest)).called(1),
    );
  }

  test('search expires once after remaining time, repeated snapshots do not reset it', () {
    fakeAsync((async) {
      final rides = StreamController<Result<Ride?>>();
      when(() => watchRide(sampleRideId)).thenAnswer((_) => rides.stream);
      when(() => clock.now())
          .thenReturn(sampleRide.requestedAt.add(const Duration(seconds: 20)));
      when(() => expire(sampleRideId)).thenAnswer((_) async => Ok(noDriver));
      final bloc = build()..add(subscribe);
      async.flushMicrotasks();
      rides.add(Ok(sampleRide));
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 39));
      rides.add(Ok(sampleRide));
      async.flushMicrotasks();
      verifyNever(() => expire(any()));
      async.elapse(const Duration(seconds: 1));
      async.flushMicrotasks();
      verify(() => expire(sampleRideId)).called(1);
      expect(bloc.state.ride, sampleRide);
      async.elapse(const Duration(minutes: 2));
      verifyNever(() => expire(any()));
      unawaited(bloc.close());
      unawaited(rides.close());
      async.flushMicrotasks();
    });
  });

  for (final change in ['accepted', 'resubscribe', 'close']) {
    test('timer cancelled on $change', () {
      fakeAsync((async) {
        final rides = StreamController<Result<Ride?>>.broadcast();
        when(() => watchRide(sampleRideId)).thenAnswer((_) => rides.stream);
        final bloc = build()..add(subscribe);
        async.flushMicrotasks();
        rides.add(Ok(sampleRide));
        async.flushMicrotasks();
        if (change == 'accepted') rides.add(Ok(rideWith(RideStatus.accepted)));
        if (change == 'resubscribe') bloc.add(subscribe);
        if (change == 'close') unawaited(bloc.close());
        async.flushMicrotasks();
        async.elapse(const Duration(minutes: 2));
        verifyNever(() => expire(any()));
        unawaited(bloc.close());
        unawaited(rides.close());
        async.flushMicrotasks();
      });
    });
  }
  test('other statuses do not arm timer', () {
    fakeAsync((async) {
      stub([Ok(noDriver)]);
      final bloc = build()..add(subscribe);
      async.flushMicrotasks();
      async.elapse(const Duration(minutes: 2));
      verifyNever(() => expire(any()));
      unawaited(bloc.close());
      async.flushMicrotasks();
    });
  });
  for (final failure in [
    const ValidationFailure('Already accepted'),
    const ServerFailure(),
  ]) {
    blocTest<RideBloc, RideState>(
      'timeout handles ${failure.runtimeType}',
      setUp: () =>
          when(() => expire(sampleRideId))
              .thenAnswer((_) async => Err(failure)),
      build: build,
      seed: () => RideState(status: RideViewStatus.success, ride: sampleRide),
      act: (bloc) => bloc.add(const RideSearchTimedOut()),
      expect: () => failure is ValidationFailure
          ? <RideState>[]
          : [
              RideState(
                status: RideViewStatus.success,
                ride: sampleRide,
                action: RideActionStatus.failure,
                actionFailure: failure,
              ),
            ],
    );
  }
}
