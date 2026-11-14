import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/core/utils/polyline_math.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

import '../../ride_fixtures.dart';

class _MockGoOnline extends Mock implements GoOnline {}

class _MockGoOffline extends Mock implements GoOffline {}

class _MockPublish extends Mock implements PublishDriverLocation {}

class _MockGetRoute extends Mock implements GetRoute {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  const driver = NearbyDriver(
    id: 'sim-driver-2',
    position: Coordinates(33.71, 73.06),
    bearing: 45,
    rideType: RideType.economy,
  );
  final ride = RideModel.fromEntity(sampleRide);
  final pickup = ride.pickup.coordinates;
  final corner = GeoMath.offset(driver.position, 800, 90);
  final road = TripRoute(
    distanceMeters: 1500,
    durationSeconds: 240,
    points: [driver.position, corner, pickup],
  );
  final roadLength = PolylineMath.lengthMeters(road.points);

  late _MockGoOnline goOnline;
  late _MockGoOffline goOffline;
  late _MockPublish publish;
  late _MockGetRoute getRoute;
  late _MockLogger logger;
  late SimulatedTripDriver tripDriver;
  late List<(RideStatus, RideStatus)> writes;
  late RideStatus? status;

  setUpAll(() {
    registerFallbackValue(
      const DriverLocation(
        driverId: 'x',
        rideType: RideType.bike,
        position: Coordinates(0, 0),
        bearing: 0,
      ),
    );
    registerFallbackValue(
      const RouteParams(from: Coordinates(0, 0), to: Coordinates(0, 0)),
    );
  });

  setUp(() {
    goOnline = _MockGoOnline();
    goOffline = _MockGoOffline();
    publish = _MockPublish();
    getRoute = _MockGetRoute();
    logger = _MockLogger();
    when(() => goOnline(any())).thenAnswer((_) async => const Ok(null));
    when(() => goOffline(any())).thenAnswer((_) async => const Ok(null));
    when(() => publish(any())).thenAnswer((_) async => const Ok(null));
    when(
      () => getRoute(any()),
    ).thenAnswer((_) async => Ok<TripRoute?>(road));
    tripDriver = SimulatedTripDriver(
      goOnline: goOnline,
      goOffline: goOffline,
      publishLocation: publish,
      getRoute: getRoute,
      logger: logger,
    );
    writes = [];
    status = RideStatus.accepted;
  });

  RideModel advance(RideStatus from, RideStatus to) {
    writes.add((from, to));
    status = to;
    return ride.withStatus(to);
  }

  void drive({
    RideModel Function(RideStatus, RideStatus)? onAdvance,
  }) => tripDriver.drive(
    ride: ride,
    driver: driver,
    advance: onAdvance ?? advance,
    readStatus: () => status,
  );

  List<DriverLocation> published() => [
    for (final call in verify(() => publish(captureAny())).captured)
      call as DriverLocation,
  ];

  test('goes online at the matched position, then sets off after 2 s', () {
    fakeAsync((async) {
      drive();
      async.flushMicrotasks();

      final location =
          verify(() => goOnline(captureAny())).captured.single
              as DriverLocation;
      expect(location.driverId, driver.id);
      expect(location.position, driver.position);
      expect(location.bearing, driver.bearing);
      expect(location.rideType, ride.rideType);

      async.elapse(const Duration(milliseconds: 1999));
      expect(writes, isEmpty);
      async.elapse(const Duration(milliseconds: 1));
      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);
      verifyNever(() => goOffline(any()));
      tripDriver.dispose();
    });
  });

  test('asks for the road from the matched position to the pickup', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 2));

      final params =
          verify(() => getRoute(captureAny())).captured.single as RouteParams;
      expect(params.from, driver.position);
      expect(params.to, pickup);
      tripDriver.dispose();
    });
  });

  test('publishes along the road every second with growing distance', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 2));
      async.elapse(const Duration(seconds: 5));

      final locations = published();
      expect(locations, hasLength(5));
      var previous = -1.0;
      for (final (i, location) in locations.indexed) {
        expect(location.driverId, driver.id);
        expect(location.rideType, ride.rideType);
        final along = PolylineMath.distanceAlong(
          road.points,
          location.position,
        );
        expect(along, closeTo(roadLength * (i + 1) / 15, 3));
        expect(along, greaterThan(previous));
        previous = along;
      }
      expect(locations.first.bearing, closeTo(90, 1));
      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);
      tripDriver.dispose();
    });
  });

  test('arrives after 15 s at the pickup and moves to driver arrived', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 2));
      async.elapse(const Duration(milliseconds: 14999));
      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);

      async.elapse(const Duration(milliseconds: 1));
      expect(writes, [
        (RideStatus.accepted, RideStatus.driverArriving),
        (RideStatus.driverArriving, RideStatus.driverArrived),
      ]);
      final locations = published();
      expect(locations, hasLength(15));
      expect(locations.last.position, pickup);
      verifyNever(() => goOffline(any()));
      // Only the pickup wait is left.
      expect(async.pendingTimers, hasLength(1));
      tripDriver.dispose();
    });
  });

  for (final (name, answer) in [
    ('a failed route', () async => const Err<TripRoute?>(ServerFailure())),
    ('no route', () async => const Ok<TripRoute?>(null)),
    (
      'a one-point route',
      () async => Ok<TripRoute?>(
        TripRoute(
          distanceMeters: 0,
          durationSeconds: 0,
          points: [driver.position],
        ),
      ),
    ),
  ]) {
    test('$name drives a straight line to the pickup', () {
      when(() => getRoute(any())).thenAnswer((_) => answer());
      fakeAsync((async) {
        drive();
        async.elapse(const Duration(seconds: 2));
        async.elapse(const Duration(seconds: 7));

        final locations = published();
        expect(locations, hasLength(7));
        final total = GeoMath.distanceMeters(driver.position, pickup);
        for (final (i, location) in locations.indexed) {
          expect(
            GeoMath.distanceMeters(driver.position, location.position),
            closeTo(total * (i + 1) / 15, 3),
          );
        }
        async.elapse(const Duration(seconds: 8));
        expect(writes.last, (
          RideStatus.driverArriving,
          RideStatus.driverArrived,
        ));
        expect(async.pendingTimers, hasLength(1));
        tripDriver.dispose();
      });
    });
  }

  test('a failed publish is logged without details and driving goes on', () {
    when(
      () => publish(any()),
    ).thenAnswer((_) async => const Err<void>(ServerFailure()));
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 17));

      verify(
        () => logger.warning('Simulated driver could not publish its location'),
      ).called(15);
      expect(writes.last, (
        RideStatus.driverArriving,
        RideStatus.driverArrived,
      ));
    });
  });

  test('a rider cancel mid-approach stops the ticks and goes offline', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 2));
      async.elapse(const Duration(seconds: 4));
      verify(() => publish(any())).called(4);

      status = RideStatus.cancelledByRider;
      async.elapse(const Duration(seconds: 1));
      async.elapse(const Duration(seconds: 20));

      verifyNever(() => publish(any()));
      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);
      verify(() => goOffline(driver.id)).called(1);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('stopping mid-approach stops the ticks and goes offline', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 2));
      async.elapse(const Duration(seconds: 3));
      tripDriver.stop(ride.id);
      clearInteractions(publish);
      async.elapse(const Duration(seconds: 20));

      verifyNever(() => publish(any()));
      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);
      verify(() => goOffline(driver.id)).called(1);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('stopping while the route loads publishes nothing', () {
    fakeAsync((async) {
      final pending = Completer<Result<TripRoute?>>();
      when(() => getRoute(any())).thenAnswer((_) => pending.future);
      drive();
      async.elapse(const Duration(seconds: 2));
      tripDriver.stop(ride.id);
      pending.complete(Ok<TripRoute?>(road));
      async.elapse(const Duration(seconds: 20));

      verifyNever(() => publish(any()));
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a cancel while going online makes no driver arriving write', () {
    fakeAsync((async) {
      final pending = Completer<Result<void>>();
      when(() => goOnline(any())).thenAnswer((_) => pending.future);
      drive();
      async.elapse(const Duration(seconds: 2));
      tripDriver.stop(ride.id);
      pending.complete(const Ok(null));
      async.elapse(const Duration(seconds: 20));

      expect(writes, isEmpty);
      verifyNever(() => getRoute(any()));
      verifyNever(() => publish(any()));
      verify(() => goOffline(driver.id)).called(1);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a stale run does not touch a ride driven again', () {
    fakeAsync((async) {
      final pending = Completer<Result<void>>();
      when(() => goOnline(any())).thenAnswer((_) => pending.future);
      drive();
      async.elapse(const Duration(seconds: 2));
      when(() => goOnline(any())).thenAnswer((_) async => const Ok(null));
      drive();
      pending.complete(const Ok(null));
      async.elapse(const Duration(seconds: 2));

      expect(writes, [(RideStatus.accepted, RideStatus.driverArriving)]);
      tripDriver.dispose();
    });
  });

  test('a rejected status write takes the driver offline', () {
    fakeAsync((async) {
      drive(
        onAdvance: (from, to) =>
            throw const ServerException('Ride status changed'),
      );
      async.elapse(const Duration(seconds: 2));
      verify(() => goOffline(driver.id)).called(1);
      verifyNever(() => publish(any()));
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('a rejected arrival write takes the driver offline', () {
    fakeAsync((async) {
      drive(
        onAdvance: (from, to) {
          if (to == RideStatus.driverArrived) {
            throw const ServerException('Ride status changed');
          }
          return advance(from, to);
        },
      );
      async.elapse(const Duration(seconds: 17));
      verify(() => goOffline(driver.id)).called(1);
      expect(async.pendingTimers, isEmpty);
    });
  });

  test('stopping before the delay writes nothing and goes offline', () {
    fakeAsync((async) {
      drive();
      async.elapse(const Duration(seconds: 1));
      tripDriver.stop(ride.id);
      async.elapse(const Duration(seconds: 5));
      expect(writes, isEmpty);
      verify(() => goOffline(driver.id)).called(1);
    });
  });

  test('dispose cancels pending timers, also mid-approach', () {
    fakeAsync((async) {
      drive();
      tripDriver.dispose();
      expect(async.pendingTimers, isEmpty);
      async.elapse(const Duration(seconds: 5));
      expect(writes, isEmpty);

      drive();
      async.elapse(const Duration(seconds: 5));
      tripDriver.dispose();
      expect(async.pendingTimers, isEmpty);
      clearInteractions(publish);
      async.elapse(const Duration(seconds: 20));
      verifyNever(() => publish(any()));
    });
  });

  test('a faster tick and shorter approach are honoured', () {
    final quick = SimulatedTripDriver(
      goOnline: goOnline,
      goOffline: goOffline,
      publishLocation: publish,
      getRoute: getRoute,
      logger: logger,
      assignDelay: const Duration(seconds: 1),
      approachDuration: const Duration(seconds: 2),
      tick: const Duration(milliseconds: 500),
    );
    fakeAsync((async) {
      quick.drive(
        ride: ride,
        driver: driver,
        advance: advance,
        readStatus: () => status,
      );
      async.elapse(const Duration(seconds: 3));
      verify(() => publish(any())).called(4);
      expect(writes.last, (
        RideStatus.driverArriving,
        RideStatus.driverArrived,
      ));
    });
  });

  group('the trip', () {
    final tripPoints = ride.route.points;
    final tripLength = PolylineMath.lengthMeters(tripPoints);
    final dropoff = ride.dropoff.coordinates;

    test('starts 8 s after arriving and completes 25 s later, offline', () {
      fakeAsync((async) {
        drive();
        async.elapse(const Duration(seconds: 17));
        expect(writes.last, (
          RideStatus.driverArriving,
          RideStatus.driverArrived,
        ));
        clearInteractions(publish);

        async.elapse(const Duration(milliseconds: 7999));
        expect(writes, hasLength(2));
        async.elapse(const Duration(milliseconds: 1));
        expect(writes.last, (RideStatus.driverArrived, RideStatus.inProgress));

        async.elapse(const Duration(milliseconds: 24999));
        expect(writes, hasLength(3));
        verifyNever(() => goOffline(any()));
        async.elapse(const Duration(milliseconds: 1));

        expect(writes, [
          (RideStatus.accepted, RideStatus.driverArriving),
          (RideStatus.driverArriving, RideStatus.driverArrived),
          (RideStatus.driverArrived, RideStatus.inProgress),
          (RideStatus.inProgress, RideStatus.completed),
        ]);
        final locations = published();
        expect(locations, hasLength(25));
        expect(locations.last.position, dropoff);
        var previous = -1.0;
        for (final (i, location) in locations.indexed.take(24)) {
          final along = PolylineMath.distanceAlong(
            tripPoints,
            location.position,
          );
          expect(along, closeTo(tripLength * (i + 1) / 25, 3));
          expect(along, greaterThan(previous));
          previous = along;
        }
        verify(() => goOffline(driver.id)).called(1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a cancel during the pickup wait writes nothing more', () {
      fakeAsync((async) {
        drive();
        async.elapse(const Duration(seconds: 17));
        clearInteractions(publish);

        status = RideStatus.cancelledByRider;
        async.elapse(const Duration(seconds: 8));
        async.elapse(const Duration(seconds: 40));

        expect(writes, hasLength(2));
        expect(
          writes.any((write) => write.$2 == RideStatus.inProgress),
          isFalse,
        );
        verifyNever(() => publish(any()));
        verify(() => goOffline(driver.id)).called(1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('stopping during the pickup wait writes nothing and goes offline', () {
      fakeAsync((async) {
        drive();
        async.elapse(const Duration(seconds: 17));
        tripDriver.stop(ride.id);
        async.elapse(const Duration(seconds: 40));

        expect(writes, hasLength(2));
        verify(() => goOffline(driver.id)).called(1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a rejected start write takes the driver offline', () {
      fakeAsync((async) {
        drive(
          onAdvance: (from, to) {
            if (to == RideStatus.inProgress) {
              throw const ServerException('Ride status changed');
            }
            return advance(from, to);
          },
        );
        async.elapse(const Duration(seconds: 25));
        verify(() => goOffline(driver.id)).called(1);
        async.elapse(const Duration(seconds: 40));
        expect(
          writes.any((write) => write.$2 == RideStatus.completed),
          isFalse,
        );
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a cancel mid-trip stops the ticks and goes offline', () {
      fakeAsync((async) {
        drive();
        async.elapse(const Duration(seconds: 25));
        async.elapse(const Duration(seconds: 5));
        clearInteractions(publish);

        status = RideStatus.cancelledByRider;
        async.elapse(const Duration(seconds: 30));

        verifyNever(() => publish(any()));
        expect(writes.last, (RideStatus.driverArrived, RideStatus.inProgress));
        verify(() => goOffline(driver.id)).called(1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a route with one point drives a straight line to the drop-off', () {
      final degenerate = RideModel.fromEntity(
        Ride(
          id: sampleRide.id,
          riderId: sampleRide.riderId,
          status: sampleRide.status,
          pickup: sampleRide.pickup,
          dropoff: sampleRide.dropoff,
          rideType: sampleRide.rideType,
          route: TripRoute(
            distanceMeters: 0,
            durationSeconds: 0,
            points: [pickup],
          ),
          fare: sampleRide.fare,
          paymentMethod: sampleRide.paymentMethod,
          requestedAt: sampleRide.requestedAt,
        ),
      );
      fakeAsync((async) {
        tripDriver.drive(
          ride: degenerate,
          driver: driver,
          advance: advance,
          readStatus: () => status,
        );
        async.elapse(const Duration(seconds: 50));

        expect(writes.last, (RideStatus.inProgress, RideStatus.completed));
        expect(published().last.position, dropoff);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('a failed completion write still ends the run offline', () {
      fakeAsync((async) {
        drive(
          onAdvance: (from, to) {
            if (to == RideStatus.completed) {
              throw const ServerException('Ride status changed');
            }
            return advance(from, to);
          },
        );
        async.elapse(const Duration(seconds: 50));
        verify(() => goOffline(driver.id)).called(1);
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('shorter waits and trips are honoured', () {
      final quick = SimulatedTripDriver(
        goOnline: goOnline,
        goOffline: goOffline,
        publishLocation: publish,
        getRoute: getRoute,
        logger: logger,
        assignDelay: const Duration(seconds: 1),
        approachDuration: const Duration(seconds: 1),
        pickupWait: const Duration(seconds: 1),
        tripDuration: const Duration(seconds: 2),
      );
      fakeAsync((async) {
        quick.drive(
          ride: ride,
          driver: driver,
          advance: advance,
          readStatus: () => status,
        );
        async.elapse(const Duration(seconds: 5));
        expect(writes.last, (RideStatus.inProgress, RideStatus.completed));
      });
    });
  });
}
