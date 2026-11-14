import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

void main() {
  const estimator = PickupEtaEstimator();
  const pickup = Coordinates(33.7, 73.05);

  NearbyDriver driverAt(
    double meters, {
    RideType type = RideType.economy,
    String id = 'd',
  }) => NearbyDriver(
    id: id,
    position: GeoMath.offset(pickup, meters, 90),
    bearing: 0,
    rideType: type,
  );

  Duration? eta(Iterable<NearbyDriver> drivers, {RideType? type}) =>
      estimator.estimate(
        pickup: pickup,
        type: type ?? RideType.economy,
        drivers: drivers,
      );

  test('no drivers means no estimate', () {
    expect(eta(const []), isNull);
  });

  test('only drivers of another type means no estimate', () {
    expect(eta([driverAt(500, type: RideType.bike)]), isNull);
  });

  test('the nearest driver of the type decides', () {
    final near = eta([driverAt(1500, id: 'far'), driverAt(500, id: 'near')]);
    final alone = eta([driverAt(500)]);

    expect(near, alone);
  });

  test('at least one minute, even on top of the pickup', () {
    expect(eta([driverAt(0)]), const Duration(minutes: 1));
  });

  test('rounds up to whole minutes', () {
    // 1000 m x 1.3 at 20 km/h = 234 s = 3.9 min -> 4.
    expect(eta([driverAt(1000)]), const Duration(minutes: 4));
    // 1030 m x 1.3 at 20 km/h = 241 s = 4.01 min -> 5.
    expect(eta([driverAt(1030)]), const Duration(minutes: 5));
  });

  test('a bike is faster than a car over the same distance', () {
    final bike = eta([
      driverAt(2000, type: RideType.bike),
    ], type: RideType.bike);
    final car = eta([driverAt(2000)]);

    // 2000 m x 1.3 = 2600 m: 6.24 min at 25 km/h, 7.8 min at 20 km/h.
    expect(bike, const Duration(minutes: 7));
    expect(car, const Duration(minutes: 8));
  });

  test('comfort moves at car speed', () {
    final comfort = eta(
      [driverAt(1000, type: RideType.comfort)],
      type: RideType.comfort,
    );

    expect(comfort, const Duration(minutes: 4));
  });

  group('etaFor', () {
    Duration etaOf(double meters, RideType type) => estimator.etaFor(
      from: GeoMath.offset(pickup, meters, 90),
      to: pickup,
      type: type,
    );

    test('rounds up and floors at one minute, by ride type', () {
      for (final (meters, type, minutes) in [
        (0.0, RideType.economy, 1),
        (1000.0, RideType.economy, 4),
        (1030.0, RideType.economy, 5),
        (2000.0, RideType.bike, 7),
        (2000.0, RideType.economy, 8),
        (1000.0, RideType.comfort, 4),
      ]) {
        expect(etaOf(meters, type), Duration(minutes: minutes));
      }
    });

    test('agrees with estimate for the same distance', () {
      final driver = NearbyDriver(
        id: 'd',
        position: GeoMath.offset(pickup, 1500, 90),
        bearing: 0,
        rideType: RideType.economy,
      );
      expect(
        estimator.etaFor(
          from: driver.position,
          to: pickup,
          type: RideType.economy,
        ),
        estimator.estimate(
          pickup: pickup,
          type: RideType.economy,
          drivers: [driver],
        ),
      );
    });
  });
}
