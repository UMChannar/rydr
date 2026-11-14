import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/data/datasources/simulated_trip_driver.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

import '../../ride_fixtures.dart';

class _MockGoOnline extends Mock implements GoOnline {}

class _MockGoOffline extends Mock implements GoOffline {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  const driver = NearbyDriver(
    id: 'sim-driver-2',
    position: Coordinates(33.71, 73.06),
    bearing: 45,
    rideType: RideType.economy,
  );
  final ride = RideModel.fromEntity(sampleRide);

  late _MockGoOnline goOnline;
  late _MockGoOffline goOffline;
  late SimulatedTripDriver tripDriver;
  late List<(RideStatus, RideStatus)> writes;

  setUpAll(
    () => registerFallbackValue(
      const DriverLocation(
        driverId: 'x',
        rideType: RideType.bike,
        position: Coordinates(0, 0),
        bearing: 0,
      ),
    ),
  );

  setUp(() {
    goOnline = _MockGoOnline();
    goOffline = _MockGoOffline();
    when(() => goOnline(any())).thenAnswer((_) async => const Ok(null));
    when(() => goOffline(any())).thenAnswer((_) async => const Ok(null));
    tripDriver = SimulatedTripDriver(
      goOnline: goOnline,
      goOffline: goOffline,
      logger: _MockLogger(),
    );
    writes = [];
  });

  RideModel advance(RideStatus from, RideStatus to) {
    writes.add((from, to));
    return ride.withStatus(to);
  }

  test('goes online at the matched position, then sets off after 2 s', () {
    fakeAsync((async) {
      tripDriver.drive(ride: ride, driver: driver, advance: advance);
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
    });
  });

  test('a rejected status write takes the driver offline', () {
    fakeAsync((async) {
      tripDriver.drive(
        ride: ride,
        driver: driver,
        advance: (from, to) =>
            throw const ServerException('Ride status changed'),
      );
      async.elapse(const Duration(seconds: 2));
      verify(() => goOffline(driver.id)).called(1);
    });
  });

  test('stopping before the delay writes nothing and goes offline', () {
    fakeAsync((async) {
      tripDriver.drive(ride: ride, driver: driver, advance: advance);
      async.elapse(const Duration(seconds: 1));
      tripDriver.stop(ride.id);
      async.elapse(const Duration(seconds: 5));
      expect(writes, isEmpty);
      verify(() => goOffline(driver.id)).called(1);
    });
  });

  test('dispose cancels pending timers', () {
    fakeAsync((async) {
      tripDriver.drive(ride: ride, driver: driver, advance: advance);
      tripDriver.dispose();
      expect(async.pendingTimers, isEmpty);
      async.elapse(const Duration(seconds: 5));
      expect(writes, isEmpty);
    });
  });
}
