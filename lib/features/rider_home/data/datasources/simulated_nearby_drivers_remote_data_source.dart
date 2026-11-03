import 'dart:async';
import 'dart:math';

import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/data/datasources/nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/data/models/nearby_driver_model.dart';

/// Fake drivers that wander around the requested centre. Each subscription
/// gets its own fleet; cancelling it stops the timer.
class SimulatedNearbyDriversRemoteDataSource
    implements NearbyDriversRemoteDataSource {
  SimulatedNearbyDriversRemoteDataSource({
    Random? random,
    this.tick = const Duration(seconds: 2),
    this.driverCount = 6,
    this.radiusMeters = 1500,
  }) : _random = random ?? Random();

  static const double _minSpawnMeters = 300;
  static const double _minStepMeters = 25;
  static const double _maxStepMeters = 45;
  static const double _maxTurnDegrees = 25;
  static const List<RideType> _rideTypes = [
    RideType.bike,
    RideType.economy,
    RideType.economy,
    RideType.comfort,
    RideType.bike,
    RideType.economy,
  ];

  final Random _random;
  final Duration tick;
  final int driverCount;
  final double radiusMeters;

  double _between(double min, double max) =>
      min + _random.nextDouble() * (max - min);

  @override
  Stream<List<NearbyDriverModel>> watchNearbyDrivers(Coordinates center) {
    late final StreamController<List<NearbyDriverModel>> controller;
    Timer? timer;
    final fleet = <_SimDriver>[];

    List<NearbyDriverModel> snapshot() => [
      for (final driver in fleet) driver.toModel(),
    ];

    controller = StreamController<List<NearbyDriverModel>>(
      onListen: () {
        for (var i = 0; i < driverCount; i++) {
          final bearing = _between(0, 360);
          fleet.add(
            _SimDriver(
              id: 'sim-driver-${i + 1}',
              rideType: _rideTypes[i % _rideTypes.length],
              position: GeoMath.offset(
                center,
                _between(_minSpawnMeters, radiusMeters),
                _between(0, 360),
              ),
              bearing: bearing,
            ),
          );
        }
        controller.add(snapshot());
        timer = Timer.periodic(tick, (_) {
          for (final driver in fleet) {
            _step(driver, center);
          }
          controller.add(snapshot());
        });
      },
      onCancel: () => timer?.cancel(),
    );
    return controller.stream;
  }

  void _step(_SimDriver driver, Coordinates center) {
    final meters = _between(_minStepMeters, _maxStepMeters);
    driver.bearing =
        (driver.bearing + _between(-_maxTurnDegrees, _maxTurnDegrees) + 360) %
        360;
    var next = GeoMath.offset(driver.position, meters, driver.bearing);
    if (GeoMath.distanceMeters(center, next) > radiusMeters) {
      driver.bearing = GeoMath.bearingDegrees(driver.position, center);
      next = GeoMath.offset(driver.position, meters, driver.bearing);
    }
    driver.position = next;
  }
}

class _SimDriver {
  _SimDriver({
    required this.id,
    required this.rideType,
    required this.position,
    required this.bearing,
  });

  final String id;
  final RideType rideType;
  Coordinates position;
  double bearing;

  NearbyDriverModel toModel() => NearbyDriverModel(
    id: id,
    latitude: position.latitude,
    longitude: position.longitude,
    heading: bearing,
    rideType: rideType,
  );
}
