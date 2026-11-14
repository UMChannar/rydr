import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/features/ride/data/datasources/simulated_driver_dispatch.dart';
import 'package:rydr/features/ride/data/datasources/simulated_ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

import '../../ride_fixtures.dart';

class _MockDispatch extends Mock implements SimulatedDriverDispatch {}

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

    setUpAll(() => registerFallbackValue(model));

    setUp(() {
      dispatch = _MockDispatch();
      withDispatch = SimulatedRideRemoteDataSource(
        latency: Duration.zero,
        dispatch: dispatch,
        acceptDelay: delay,
      );
    });

    test('accepts with the picked driver after the delay', () {
      when(() => dispatch.pickDriver(any()))
          .thenAnswer((_) async => 'driver-1');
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
      when(() => dispatch.pickDriver(any()))
          .thenAnswer((_) async => 'driver-1');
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
}
