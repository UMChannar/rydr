import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/ride/data/datasources/already_rated_exception.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/data/datasources/simulated_history_seeder.dart';
import 'package:uuid/uuid.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/ride/data/datasources/simulated_ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/data/datasources/simulated_request_factory.dart';
import 'package:rydr/features/booking/domain/services/fare_calculator.dart';

import 'dart:math';

import '../../../../helpers/fake_clock.dart';
import '../../../booking/booking_fixtures.dart' show blueArea;
import '../../ride_fixtures.dart';
import '../../ride_history_fixtures.dart';

class _MockDispatch extends Mock implements SimulatedDriverDispatch {}

class _MockTripDriver extends Mock implements SimulatedTripDriver {}

const _matched = NearbyDriver(
  id: 'driver-1',
  position: Coordinates(33.7, 73.05),
  bearing: 90,
  rideType: RideType.economy,
);

void main() {
  late SimulatedRideRemoteDataSource source;
  final model = RideModel.fromEntity(sampleRide);

  setUp(() => source = SimulatedRideRemoteDataSource(latency: Duration.zero));

  test('getRide returns null or the saved ride', () async {
    expect(await source.getRide(sampleRideId), isNull);
    await source.createRide(model);
    expect(await source.getRide(sampleRideId), model);
  });
  test('status update persists reason and emits to watchers', () async {
    await source.createRide(model);
    final emissions = <RideModel?>[];
    final subscription = source.watchRide(sampleRideId).listen(emissions.add);
    await pumpEventQueue();
    final updated = await source.updateStatus(
      sampleRideId,
      from: RideStatus.requested,
      to: RideStatus.cancelledByRider,
      cancelReason: CancelReason.other,
    );
    await pumpEventQueue();
    expect(updated.status, RideStatus.cancelledByRider);
    expect(updated.cancelReason, CancelReason.other);
    expect(await source.getRide(sampleRideId), updated);
    expect(emissions, [model, updated]);
    await subscription.cancel();
  });
  test('stale status throws and leaves the stored ride unchanged', () async {
    await source.createRide(model);
    final updated = await source.updateStatus(
      sampleRideId,
      from: RideStatus.requested,
      to: RideStatus.accepted,
    );
    await expectLater(
      source.updateStatus(
        sampleRideId,
        from: RideStatus.requested,
        to: RideStatus.noDriverFound,
      ),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'Ride status changed',
        ),
      ),
    );
    expect(await source.getRide(sampleRideId), updated);
  });
  test(
    'a transition the state machine forbids throws and changes nothing',
    () async {
      await source.createRide(model);
      await expectLater(
        source.updateStatus(
          sampleRideId,
          from: RideStatus.requested,
          to: RideStatus.inProgress,
        ),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            'Invalid status change',
          ),
        ),
      );
      expect(await source.getRide(sampleRideId), model);
    },
  );
  test('updating a missing ride throws', () async {
    await expectLater(
      source.updateStatus(
        'missing',
        from: RideStatus.requested,
        to: RideStatus.accepted,
      ),
      throwsA(isA<ServerException>()),
    );
  });

  test('an unknown ride is null', () async {
    expect(await source.watchRide('missing').first, isNull);
  });

  test('a created ride can be watched', () async {
    await source.createRide(model);

    expect(await source.watchRide(sampleRideId).first, model);
  });

  test('a watcher sees the ride once it is created', () async {
    final emissions = <RideModel?>[];
    final subscription = source.watchRide(sampleRideId).listen(emissions.add);
    await pumpEventQueue();

    await source.createRide(model);
    await pumpEventQueue();

    expect(emissions, [null, model]);
    await subscription.cancel();
  });

  test('other rides do not wake a watcher', () async {
    final emissions = <RideModel?>[];
    final subscription = source.watchRide('other').listen(emissions.add);
    await pumpEventQueue();

    await source.createRide(model);
    await pumpEventQueue();

    expect(emissions, [null]);
    await subscription.cancel();
  });

  group('simulated driver acceptance', () {
    const delay = Duration(seconds: 5);
    late _MockDispatch dispatch;
    late SimulatedRideRemoteDataSource withDispatch;

    setUpAll(() {
      registerFallbackValue(model);
      registerFallbackValue(_matched);
      registerFallbackValue((RideStatus from, RideStatus to) => model);
    });

    setUp(() {
      dispatch = _MockDispatch();
      withDispatch = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        dispatch: dispatch,
        acceptDelay: delay,
      );
    });

    test('accepts with the picked driver after the delay', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => _matched);
      fakeAsync((async) {
        unawaited(withDispatch.createRide(model));
        async.elapse(const Duration(seconds: 4));
        RideModel? stored;
        unawaited(withDispatch.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.requested);
        async.elapse(const Duration(seconds: 1));
        unawaited(withDispatch.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.accepted);
        expect(stored?.driverId, 'driver-1');
      });
    });

    test('a rider cancel before the delay makes the accept a no-op', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => _matched);
      fakeAsync((async) {
        unawaited(withDispatch.createRide(model));
        async.elapse(Duration.zero);
        unawaited(
          withDispatch.updateStatus(
            sampleRideId,
            from: RideStatus.requested,
            to: RideStatus.cancelledByRider,
            cancelReason: CancelReason.other,
          ),
        );
        async.elapse(delay);
        verify(() => dispatch.pickDriver(any())).called(1);
        RideModel? stored;
        unawaited(withDispatch.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.cancelledByRider);
        expect(stored?.driverId, isNull);
      });
    });

    test('the accepted ride starts the trip driver, which can advance it', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => _matched);
      final tripDriver = _MockTripDriver();
      final driving = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        dispatch: dispatch,
        tripDriver: tripDriver,
        acceptDelay: delay,
      );
      fakeAsync((async) {
        unawaited(driving.createRide(model));
        async.elapse(delay);
        final captured = verify(
          () => tripDriver.drive(
            ride: captureAny(named: 'ride'),
            driver: captureAny(named: 'driver'),
            advance: captureAny(named: 'advance'),
            readStatus: captureAny(named: 'readStatus'),
          ),
        ).captured;
        expect((captured[0] as RideModel).status, RideStatus.accepted);
        expect(captured[1], _matched);
        final advance =
            captured[2] as RideModel Function(RideStatus, RideStatus);
        expect(
          advance(RideStatus.accepted, RideStatus.driverArriving).status,
          RideStatus.driverArriving,
        );
        expect(
          () => advance(RideStatus.accepted, RideStatus.driverArriving),
          throwsA(isA<ServerException>()),
        );
        final readStatus = captured[3] as RideStatus? Function();
        expect(readStatus(), RideStatus.driverArriving);
      });
    });

    test('arriving stamps arrivedAt from the clock', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => _matched);
      final tripDriver = _MockTripDriver();
      final clock = FakeClock(DateTime.utc(2026, 11, 14, 10, 30));
      final driving = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        dispatch: dispatch,
        tripDriver: tripDriver,
        acceptDelay: delay,
        clock: clock,
      );
      fakeAsync((async) {
        unawaited(driving.createRide(model));
        async.elapse(delay);
        final advance =
            verify(
                  () => tripDriver.drive(
                    ride: any(named: 'ride'),
                    driver: any(named: 'driver'),
                    advance: captureAny(named: 'advance'),
                    readStatus: any(named: 'readStatus'),
                  ),
                ).captured.single
                as RideModel Function(RideStatus, RideStatus);
        advance(RideStatus.accepted, RideStatus.driverArriving);
        final arrived = advance(
          RideStatus.driverArriving,
          RideStatus.driverArrived,
        );
        expect(
          arrived.arrivedAtMs,
          DateTime.utc(2026, 11, 14, 10, 30).millisecondsSinceEpoch,
        );
        expect(arrived.startedAtMs, isNull);
      });
    });

    test(
      'the trip stamps startedAt and completedAt, and completing stops it',
      () {
        when(() => dispatch.pickDriver(any()))
            .thenAnswer((_) async => _matched);
        final tripDriver = _MockTripDriver();
        final clock = FakeClock(DateTime.utc(2026, 11, 14, 10, 30));
        final driving = SimulatedRideRemoteDataSource(
          latency: Duration.zero,
          dispatch: dispatch,
          tripDriver: tripDriver,
          acceptDelay: delay,
          clock: clock,
        );
        fakeAsync((async) {
          unawaited(driving.createRide(model));
          async.elapse(delay);
          final advance =
              verify(
                    () => tripDriver.drive(
                      ride: any(named: 'ride'),
                      driver: any(named: 'driver'),
                      advance: captureAny(named: 'advance'),
                      readStatus: any(named: 'readStatus'),
                    ),
                  ).captured.single
                  as RideModel Function(RideStatus, RideStatus);
          advance(RideStatus.accepted, RideStatus.driverArriving);
          advance(RideStatus.driverArriving, RideStatus.driverArrived);
          clock.advance(const Duration(minutes: 1));
          final started = advance(
            RideStatus.driverArrived,
            RideStatus.inProgress,
          );
          expect(
            started.startedAtMs,
            DateTime.utc(2026, 11, 14, 10, 31).millisecondsSinceEpoch,
          );
          expect(started.completedAtMs, isNull);
          verifyNever(() => tripDriver.stop(any()));

          clock.advance(const Duration(minutes: 1));
          final done = advance(RideStatus.inProgress, RideStatus.completed);
          expect(
            done.completedAtMs,
            DateTime.utc(2026, 11, 14, 10, 32).millisecondsSinceEpoch,
          );
          expect(done.startedAtMs, started.startedAtMs);
          verify(() => tripDriver.stop(sampleRideId)).called(1);
        });
      },
    );

    for (final terminal in [
      (RideStatus.cancelledByRider, CancelReason.other),
      (RideStatus.cancelledByDriver, null),
    ]) {
      test('${terminal.$1.name} stops the trip driver', () async {
        final tripDriver = _MockTripDriver();
        final stopping = SimulatedRideRemoteDataSource(
          latency: Duration.zero,
          tripDriver: tripDriver,
        );
        await stopping.createRide(
          model.withStatus(RideStatus.driverArriving, driverId: 'driver-1'),
        );
        verifyNever(() => tripDriver.stop(any()));

        await stopping.updateStatus(
          sampleRideId,
          from: RideStatus.driverArriving,
          to: terminal.$1,
          cancelReason: terminal.$2,
        );

        verify(() => tripDriver.stop(sampleRideId)).called(1);
      });
    }

    test('a rejected write does not stop the trip driver', () async {
      final tripDriver = _MockTripDriver();
      final stopping = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        tripDriver: tripDriver,
      );
      await stopping.createRide(model);
      await expectLater(
        stopping.updateStatus(
          sampleRideId,
          from: RideStatus.accepted,
          to: RideStatus.cancelledByRider,
        ),
        throwsA(isA<ServerException>()),
      );
      verifyNever(() => tripDriver.stop(any()));
    });

    test('a cancelled ride does not start the trip driver', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => _matched);
      final tripDriver = _MockTripDriver();
      final driving = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        dispatch: dispatch,
        tripDriver: tripDriver,
        acceptDelay: delay,
      );
      fakeAsync((async) {
        unawaited(driving.createRide(model));
        async.elapse(Duration.zero);
        unawaited(
          driving.updateStatus(
            sampleRideId,
            from: RideStatus.requested,
            to: RideStatus.cancelledByRider,
            cancelReason: CancelReason.other,
          ),
        );
        async.elapse(delay);
        verifyNever(
          () => tripDriver.drive(
            ride: any(named: 'ride'),
            driver: any(named: 'driver'),
            advance: any(named: 'advance'),
            readStatus: any(named: 'readStatus'),
          ),
        );
      });
    });

    test('no driver picked leaves the ride requested', () {
      when(() => dispatch.pickDriver(any())).thenAnswer((_) async => null);
      fakeAsync((async) {
        unawaited(withDispatch.createRide(model));
        async.elapse(delay);
        verify(() => dispatch.pickDriver(any())).called(1);
        RideModel? stored;
        unawaited(withDispatch.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.requested);
      });
    });

    test('without a dispatch the ride stays requested', () {
      fakeAsync((async) {
        final plain = SimulatedRideRemoteDataSource(
          latency: Duration.zero,
          acceptDelay: delay,
        );
        unawaited(plain.createRide(model));
        async.elapse(delay);
        RideModel? stored;
        unawaited(plain.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.requested);
      });
    });

    test('updateStatus sets the driver', () async {
      await source.createRide(model);
      final updated = await source.updateStatus(
        sampleRideId,
        from: RideStatus.requested,
        to: RideStatus.accepted,
        driverId: 'driver-1',
      );
      expect(updated.driverId, 'driver-1');
    });
  });

  group('watchOpenRequests', () {
    final pickup = sampleRide.pickup.coordinates;

    RideModel ride(
      String id, {
      RideType type = RideType.economy,
      int atMs = 0,
      Coordinates? at,
    }) {
      final base = RideModel.fromEntity(sampleRide);
      return RideModel(
        id: id,
        riderId: base.riderId,
        status: RideStatus.requested,
        pickup: at == null
            ? base.pickup
            : Place(
                id: 'far',
                name: 'Far',
                address: '',
                coordinates: at,
              ),
        dropoff: base.dropoff,
        rideType: type,
        route: base.route,
        fare: base.fare,
        paymentMethod: base.paymentMethod,
        requestedAtMs: atMs,
      );
    }

    Future<List<List<RideModel>>> collect(
      Future<void> Function() act, {
      RideType type = RideType.economy,
    }) async {
      final emissions = <List<RideModel>>[];
      final subscription = source
          .watchOpenRequests(
            center: pickup,
            rideType: type,
            radiusMeters: 1000,
          )
          .listen(emissions.add);
      await pumpEventQueue();
      await act();
      await pumpEventQueue();
      await subscription.cancel();
      return emissions;
    }

    test(
      'emits the requested rides of the type within the radius, oldest first',
      () async {
        final feed = await collect(() async {
          await source.createRide(ride('late', atMs: 20));
          await source.createRide(ride('early', atMs: 10));
          await source.createRide(ride('bike', type: RideType.bike));
          await source.createRide(
            ride('far', at: const Coordinates(34.5, 74)),
          );
        });

        expect(feed.first, isEmpty);
        expect([for (final r in feed.last) r.id], ['early', 'late']);
      },
    );

    test('a ride leaves the feed once it is accepted', () async {
      await source.createRide(ride('a'));

      final feed = await collect(() async {
        await source.updateStatus(
          'a',
          from: RideStatus.requested,
          to: RideStatus.accepted,
          driverId: 'driver-1',
        );
      });

      expect([for (final r in feed.first) r.id], ['a']);
      expect(feed.last, isEmpty);
    });
  });

  group('simulated requests', () {
    final clock = FakeClock(DateTime.utc(2026, 11, 14, 9));
    late SimulatedRideRemoteDataSource generating;
    late List<List<RideModel>> feed;

    var idCount = 0;

    SimulatedRideRemoteDataSource build({
      Clock? withClock,
      int maxOpen = 3,
    }) => SimulatedRideRemoteDataSource(
      latency: Duration.zero,
      clock: withClock ?? clock,
      maxOpenGenerated: maxOpen,
      newId: () => 'sim-ride-${++idCount}',
      requestFactory: SimulatedRequestFactory(
        random: Random(1),
        fareCalculator: const FareCalculator(),
      ),
    );

    StreamSubscription<List<RideModel>> watch({
      RideType type = RideType.economy,
      double radius = 5000,
    }) => generating
        .watchOpenRequests(
          center: blueArea,
          rideType: type,
          radiusMeters: radius,
        )
        .listen(feed.add);

    setUp(() {
      idCount = 0;
      generating = build();
      feed = [];
    });

    List<String> ids() => [for (final r in feed.last) r.id];

    test('the first request appears after 4 s and the next after 24 s', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 3, milliseconds: 900));
        expect(feed.last, isEmpty);
        async.elapse(const Duration(milliseconds: 100));
        expect(ids(), ['sim-ride-1']);
        async.elapse(const Duration(seconds: 19, milliseconds: 900));
        expect(ids(), ['sim-ride-1']);
        async.elapse(const Duration(milliseconds: 100));
        expect(ids(), ['sim-ride-1', 'sim-ride-2']);
        unawaited(sub.cancel());
      });
    });

    test('opens one request per interval while below the cap', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 59));
        expect(ids(), ['sim-ride-1', 'sim-ride-2', 'sim-ride-3']);
        unawaited(sub.cancel());
      });
    });

    test('a tick at the cap adds nothing', () {
      generating = build(maxOpen: 1);
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        expect(ids(), ['sim-ride-1']);
        // Ticks at 24 s and 44 s find one request open and skip.
        async.elapse(const Duration(seconds: 50));
        expect(ids(), ['sim-ride-1']);
        expect(idCount, 1);
        unawaited(sub.cancel());
      });
    });

    test('a request opens again once the open one is accepted', () {
      generating = build(maxOpen: 1);
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        unawaited(
          generating.updateStatus(
            'sim-ride-1',
            from: RideStatus.requested,
            to: RideStatus.accepted,
            driverId: 'driver-1',
          ),
        );
        async.elapse(const Duration(seconds: 20));
        expect(ids(), ['sim-ride-2']);
        unawaited(sub.cancel());
      });
    });

    test('a request opens again once the open one expires', () {
      generating = build(maxOpen: 1);
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 59));
        expect(ids(), ['sim-ride-1']);
        // Expiry at 64 s, then the tick at 84 s.
        async.elapse(const Duration(seconds: 26));
        expect(ids(), ['sim-ride-2']);
        unawaited(sub.cancel());
      });
    });

    test('generated rides get UUID v4 ids by default', () {
      fakeAsync((async) {
        final source = SimulatedRideRemoteDataSource(
          latency: Duration.zero,
          clock: clock,
          requestFactory: SimulatedRequestFactory(
            random: Random(1),
            fareCalculator: const FareCalculator(),
          ),
        );
        final sub = source
            .watchOpenRequests(
              center: blueArea,
              rideType: RideType.economy,
              radiusMeters: 5000,
            )
            .listen(feed.add);
        async.elapse(const Duration(seconds: 25));
        final generated = [for (final r in feed.last) r.id];
        expect(generated, hasLength(2));
        expect(generated.toSet(), hasLength(2));
        for (final id in generated) {
          expect(
            id,
            matches(
              RegExp(
                r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
                r'[0-9a-f]{12}$',
              ),
            ),
          );
        }
        unawaited(sub.cancel());
      });
    });

    test('a request expires to no driver found after 60 s', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 64));
        expect(ids(), isNot(contains('sim-ride-1')));
        RideModel? stored;
        unawaited(generating.getRide('sim-ride-1').then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.noDriverFound);
        unawaited(sub.cancel());
      });
    });

    test('expiry still runs after the feed is cancelled', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        unawaited(sub.cancel());
        async.elapse(const Duration(seconds: 60));
        RideModel? stored;
        unawaited(generating.getRide('sim-ride-1').then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.noDriverFound);
      });
    });

    test('cancelling the feed stops new requests', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        unawaited(sub.cancel());
        async.elapse(const Duration(minutes: 2));
        RideModel? second;
        unawaited(generating.getRide('sim-ride-2').then((r) => second = r));
        async.elapse(Duration.zero);
        expect(second, isNull);
      });
    });

    test('only the requested type is generated', () {
      fakeAsync((async) {
        final sub = watch(type: RideType.bike);
        async.elapse(const Duration(seconds: 5));
        expect(feed.last.single.rideType, RideType.bike);
        unawaited(sub.cancel());
      });
    });

    test('a request outside the radius stays out of the feed', () {
      fakeAsync((async) {
        final sub = watch(radius: 100);
        async.elapse(const Duration(seconds: 5));
        expect(feed.last, isEmpty);
        unawaited(sub.cancel());
      });
    });

    test('requests are stamped with the clock', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        expect(
          feed.last.single.requestedAtMs,
          clock.now().millisecondsSinceEpoch,
        );
        unawaited(sub.cancel());
      });
    });

    test('an accepted request leaves the feed and is not expired', () {
      fakeAsync((async) {
        final sub = watch();
        async.elapse(const Duration(seconds: 5));
        unawaited(
          generating.updateStatus(
            'sim-ride-1',
            from: RideStatus.requested,
            to: RideStatus.accepted,
            driverId: 'driver-1',
          ),
        );
        async.elapse(const Duration(seconds: 61));
        RideModel? stored;
        unawaited(generating.getRide('sim-ride-1').then((r) => stored = r));
        async.elapse(Duration.zero);
        expect(stored?.status, RideStatus.accepted);
        expect(ids(), isNot(contains('sim-ride-1')));
        unawaited(sub.cancel());
      });
    });

    test('the dispatch never accepts a generated request', () {
      final dispatch = _MockDispatch();
      fakeAsync((async) {
        final source = SimulatedRideRemoteDataSource(
          latency: Duration.zero,
          dispatch: dispatch,
          clock: clock,
          requestFactory: SimulatedRequestFactory(
            random: Random(1),
            fareCalculator: const FareCalculator(),
          ),
        );
        final sub = source
            .watchOpenRequests(
              center: blueArea,
              rideType: RideType.economy,
              radiusMeters: 5000,
            )
            .listen(feed.add);
        async.elapse(const Duration(seconds: 30));
        verifyNever(() => dispatch.pickDriver(any()));
        unawaited(sub.cancel());
      });
    });
  });

  group('reviews', () {
    final completed = RideModel.fromEntity(completedSampleRide());
    const review = DriverReviewModel(stars: 5, ratedAtMs: 1000);
    const riderReview = RiderReviewModel(stars: 4, ratedAtMs: 2000);

    test('the rider review is stored once with its tip and emitted', () async {
      await source.createRide(completed);
      final emissions = <RideModel?>[];
      final sub = source.watchRide(sampleRideId).listen(emissions.add);
      await pumpEventQueue();

      final updated = await source.setDriverReview(
        sampleRideId,
        review: review,
        tip: 5000,
      );
      await pumpEventQueue();

      expect(updated.driverReview, review);
      expect(updated.tip, 5000);
      expect(await source.getRide(sampleRideId), updated);
      expect(emissions, [completed, updated]);
      await sub.cancel();
    });

    test('a second rider review is rejected and keeps the first', () async {
      await source.createRide(completed);
      final first = await source.setDriverReview(
        sampleRideId,
        review: review,
        tip: 5000,
      );

      await expectLater(
        source.setDriverReview(
          sampleRideId,
          review: const DriverReviewModel(stars: 1, ratedAtMs: 3000),
          tip: 0,
        ),
        throwsA(isA<AlreadyRatedException>()),
      );
      expect(await source.getRide(sampleRideId), first);
    });

    test('a rider review needs an existing, completed ride', () async {
      await expectLater(
        source.setDriverReview(sampleRideId, review: review, tip: 0),
        throwsA(isA<ServerException>()),
      );
      await source.createRide(model);
      await expectLater(
        source.setDriverReview(sampleRideId, review: review, tip: 0),
        throwsA(isA<ServerException>()),
      );
      expect((await source.getRide(sampleRideId))!.driverReview, isNull);
    });

    test('the driver review is stored apart from the ride, once', () async {
      await source.createRide(completed);

      await source.setRiderReview(
        sampleRideId,
        driverId: 'driver-1',
        review: riderReview,
      );

      expect(source.riderReviewFor(sampleRideId), riderReview.toMap());
      expect(await source.getRide(sampleRideId), completed);
      await expectLater(
        source.setRiderReview(
          sampleRideId,
          driverId: 'driver-1',
          review: riderReview,
        ),
        throwsA(isA<AlreadyRatedException>()),
      );
    });

    test('the driver review is rejected for the wrong driver, a ride '
        'that is not completed and a missing ride', () async {
      await expectLater(
        source.setRiderReview(
          sampleRideId,
          driverId: 'driver-1',
          review: riderReview,
        ),
        throwsA(isA<ServerException>()),
      );
      await source.createRide(model);
      await expectLater(
        source.setRiderReview(
          sampleRideId,
          driverId: 'driver-1',
          review: riderReview,
        ),
        throwsA(isA<ServerException>()),
      );
      await source.createRide(completed);
      await expectLater(
        source.setRiderReview(
          sampleRideId,
          driverId: 'driver-2',
          review: riderReview,
        ),
        throwsA(isA<ServerException>()),
      );
      expect(source.riderReviewFor(sampleRideId), isNull);
    });

    test('two simultaneous rider reviews: the first wins', () {
      fakeAsync((async) {
        final slow = SimulatedRideRemoteDataSource(
          latency: const Duration(milliseconds: 100),
        );
        unawaited(slow.createRide(completed));
        async.elapse(const Duration(milliseconds: 100));
        const second = DriverReviewModel(stars: 1, ratedAtMs: 3000);
        Object? firstError;
        Object? secondError;
        unawaited(
          slow
              .setDriverReview(sampleRideId, review: review, tip: 5000)
              .then<void>((_) {}, onError: (Object e) => firstError = e),
        );
        unawaited(
          slow
              .setDriverReview(sampleRideId, review: second, tip: 0)
              .then<void>((_) {}, onError: (Object e) => secondError = e),
        );
        async.elapse(const Duration(milliseconds: 100));

        expect(firstError, isNull);
        expect(secondError, isA<AlreadyRatedException>());
        RideModel? stored;
        unawaited(slow.getRide(sampleRideId).then((r) => stored = r));
        async.elapse(const Duration(milliseconds: 100));
        expect(stored!.driverReview, review);
        expect(stored!.tip, 5000);
      });
    });

    test('two simultaneous driver reviews: the first wins', () {
      fakeAsync((async) {
        final slow = SimulatedRideRemoteDataSource(
          latency: const Duration(milliseconds: 100),
        );
        unawaited(slow.createRide(completed));
        async.elapse(const Duration(milliseconds: 100));
        const second = RiderReviewModel(stars: 1, ratedAtMs: 3000);
        Object? firstError;
        Object? secondError;
        unawaited(
          slow
              .setRiderReview(
                sampleRideId,
                driverId: 'driver-1',
                review: riderReview,
              )
              .then<void>((_) {}, onError: (Object e) => firstError = e),
        );
        unawaited(
          slow
              .setRiderReview(
                sampleRideId,
                driverId: 'driver-1',
                review: second,
              )
              .then<void>((_) {}, onError: (Object e) => secondError = e),
        );
        async.elapse(const Duration(milliseconds: 100));

        expect(firstError, isNull);
        expect(secondError, isA<AlreadyRatedException>());
        expect(slow.riderReviewFor(sampleRideId), riderReview.toMap());
      });
    });
  });

  group('history', () {
    SimulatedHistorySeeder seeder() => SimulatedHistorySeeder(
      factory: SimulatedRequestFactory(
        random: Random(1),
        fareCalculator: const FareCalculator(),
      ),
      clock: FakeClock(DateTime.utc(2026, 11, 14, 12)),
      random: Random(1),
      newId: () => const Uuid().v4(),
    );

    RideModel ride(
      String id, {
      String riderId = sampleRiderId,
      String? driverId = 'driver-1',
      int requestedAtMs = 1000,
      RideStatus status = RideStatus.completed,
    }) => historyModel(
      id: id,
      riderId: riderId,
      driverId: driverId,
      requestedAtMs: requestedAtMs,
      status: status,
    );

    test('a rider gets only their own finished and cancelled rides, newest '
        'first', () async {
      for (final r in [
        ride('old', requestedAtMs: 100),
        ride('new', requestedAtMs: 300),
        ride(
          'cancelled',
          requestedAtMs: 200,
          status: RideStatus.cancelledByRider,
        ),
        ride('active', status: RideStatus.inProgress),
        ride('nobody', status: RideStatus.noDriverFound),
        ride('requested', status: RideStatus.requested, driverId: null),
        ride('other', riderId: 'someone-else'),
      ]) {
        await source.createRide(r);
      }

      final rides = await source.fetchRiderHistory(sampleRiderId);

      expect(rides.map((r) => r.id), ['new', 'cancelled', 'old']);
    });

    test('a driver gets only the rides they served', () async {
      await source.createRide(ride('mine', requestedAtMs: 1));
      await source.createRide(ride('theirs', driverId: 'driver-2'));
      await source.createRide(
        ride('open', driverId: null, status: RideStatus.requested),
      );

      final rides = await source.fetchDriverHistory('driver-1');

      expect(rides.map((r) => r.id), ['mine']);
    });

    test('the limit keeps the newest rides', () async {
      for (var i = 0; i < 5; i++) {
        await source.createRide(ride('r$i', requestedAtMs: i));
      }

      final rides = await source.fetchRiderHistory(sampleRiderId, limit: 2);

      expect(rides.map((r) => r.id), ['r4', 'r3']);
    });

    test('without a seeder there is no history', () async {
      expect(await source.fetchRiderHistory('anyone'), isEmpty);
      expect(await source.fetchDriverHistory('anyone'), isEmpty);
    });

    test('a seeder fills a rider once, however often they fetch', () async {
      final seeded = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        historySeeder: seeder(),
      );

      final first = await seeded.fetchRiderHistory('rider-1');
      final second = await seeded.fetchRiderHistory('rider-1');

      expect(first, hasLength(8));
      expect(second, first);
      expect(await seeded.fetchRiderHistory('rider-2'), hasLength(8));
    });

    test('a seeder fills a driver once and keeps riders apart', () async {
      final seeded = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        historySeeder: seeder(),
      );

      final first = await seeded.fetchDriverHistory('driver-x');
      final second = await seeded.fetchDriverHistory('driver-x');

      expect(first, isNotEmpty);
      expect(second, first);
      expect(first.every((r) => r.driverId == 'driver-x'), isTrue);
      expect(await seeded.fetchRiderHistory('driver-x'), hasLength(8));
    });
  });
}
