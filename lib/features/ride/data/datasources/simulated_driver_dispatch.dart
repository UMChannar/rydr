import 'dart:async';

import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/services/driver_matcher.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';

/// Chooses which simulated driver accepts a ride: the nearest of a simulated
/// fleet around the pickup. The fleet is spawned afresh per subscription, so
/// the accepting driver is not the marker on the rider's map. The caller puts
/// the returned driver on the road at the position the matcher saw, and the
/// ride page only ever shows that car.
class SimulatedDriverDispatch {
  SimulatedDriverDispatch({
    required this._watchNearbyDrivers,
    required this._matcher,
    required this._logger,
  });

  static const _lookupTimeout = Duration(seconds: 3);

  final WatchNearbyDrivers _watchNearbyDrivers;
  final DriverMatcher _matcher;
  final AppLogger _logger;

  /// The driver to assign, or null when none qualifies or the fleet cannot be
  /// read in time.
  Future<NearbyDriver?> pickDriver(RideModel ride) async {
    try {
      final result = await _watchNearbyDrivers(
        ride.pickup.coordinates,
      ).timeout(_lookupTimeout).first;
      return switch (result) {
        Ok(:final value) => _matcher.match(
          pickup: ride.pickup.coordinates,
          rideType: ride.rideType,
          drivers: value,
        ),
        Err() => null,
      };
    } on Object catch (error, stackTrace) {
      logFailure(_logger, 'Driver lookup failed', error, stackTrace);
      return null;
    }
  }
}
