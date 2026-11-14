import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/ride/domain/services/driver_matcher.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

const _pickup = Coordinates(33.7, 73.05);

NearbyDriver _driver(
  String id,
  double meters, {
  RideType type = RideType.economy,
  double bearing = 0,
}) => NearbyDriver(
  id: id,
  position: GeoMath.offset(_pickup, meters, bearing),
  bearing: 0,
  rideType: type,
);

void main() {
  const matcher = DriverMatcher();

  NearbyDriver? match(List<NearbyDriver> drivers) => matcher.match(
    pickup: _pickup,
    rideType: RideType.economy,
    drivers: drivers,
  );

  final cases = <(String, List<NearbyDriver>, String?)>[
    ('empty list', [], null),
    (
      'no driver of the type',
      [_driver('a', 100, type: RideType.bike)],
      null,
    ),
    (
      'nearest wins',
      [_driver('far', 900), _driver('near', 200), _driver('mid', 500)],
      'near',
    ),
    (
      'ignores nearer drivers of another type',
      [_driver('bike', 50, type: RideType.bike), _driver('eco', 800)],
      'eco',
    ),
    (
      'tie goes to the smaller id',
      [
        NearbyDriver(
          id: 'b',
          position: _driver('x', 300).position,
          bearing: 0,
          rideType: RideType.economy,
        ),
        NearbyDriver(
          id: 'a',
          position: _driver('x', 300).position,
          bearing: 0,
          rideType: RideType.economy,
        ),
      ],
      'a',
    ),
    ('driver beyond 5 km is excluded', [_driver('far', 5200)], null),
    ('driver just inside 5 km is included', [_driver('in', 4999.9)], 'in'),
    ('driver just outside 5 km is excluded', [_driver('out', 5000.1)], null),
  ];

  for (final (name, drivers, expected) in cases) {
    test(name, () => expect(match(drivers)?.id, expected));
  }
}
