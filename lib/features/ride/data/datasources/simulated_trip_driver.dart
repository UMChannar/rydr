import 'dart:async';

import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

/// Plays the assigned driver in demo mode: puts the matched driver on the road
/// in the driver store and moves the ride on. Each ride has its own timer, so
/// a ride that ends can be stopped.
class SimulatedTripDriver {
  SimulatedTripDriver({
    required this._goOnline,
    required this._goOffline,
    required this._logger,
    this.assignDelay = const Duration(seconds: 2),
  });

  final GoOnline _goOnline;
  final GoOffline _goOffline;
  final AppLogger _logger;

  /// How long the driver takes to set off after accepting.
  final Duration assignDelay;

  final Map<String, Timer> _timers = {};
  final Map<String, String> _driverIds = {};

  /// Starts driving [ride] with [driver]. [advance] writes a status change
  /// and throws a `ServerException` when the ride is no longer in `from`
  /// (for example the rider cancelled), which stops the driver and takes them
  /// offline.
  void drive({
    required RideModel ride,
    required NearbyDriver driver,
    required RideModel Function(RideStatus from, RideStatus to) advance,
  }) {
    stop(ride.id);
    _driverIds[ride.id] = driver.id;
    final online = _goOnline(
      DriverLocation(
        driverId: driver.id,
        rideType: ride.rideType,
        position: driver.position,
        bearing: driver.bearing,
      ),
    );
    _timers[ride.id] = Timer(
      assignDelay,
      () => unawaited(_setOff(ride.id, driver.id, online, advance)),
    );
  }

  Future<void> _setOff(
    String rideId,
    String driverId,
    Future<Result<void>> online,
    RideModel Function(RideStatus from, RideStatus to) advance,
  ) async {
    _timers.remove(rideId);
    if (await online case Err()) {
      _logger.warning('Simulated driver could not go online');
    }
    try {
      advance(RideStatus.accepted, RideStatus.driverArriving);
    } on ServerException {
      _driverIds.remove(rideId);
      await _goOffline(driverId);
    }
  }

  /// Cancels the pending steps of [rideId] and takes its driver offline.
  void stop(String rideId) {
    _timers.remove(rideId)?.cancel();
    final driverId = _driverIds.remove(rideId);
    if (driverId != null) unawaited(_goOffline(driverId));
  }

  /// Cancels every pending step without touching the driver store.
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _driverIds.clear();
  }
}
