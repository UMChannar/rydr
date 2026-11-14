import 'dart:async';

import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/polyline_math.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

/// Plays the assigned driver in demo mode: puts the matched driver on the road
/// in the driver store, drives them to the pickup and moves the ride on. Each
/// ride has its own run, so a ride that ends can be stopped, and a step that
/// was waiting when it stopped does nothing when it wakes up.
class SimulatedTripDriver {
  SimulatedTripDriver({
    required this._goOnline,
    required this._goOffline,
    required this._publishLocation,
    required this._getRoute,
    required this._logger,
    this.assignDelay = const Duration(seconds: 2),
    this.approachDuration = const Duration(seconds: 15),
    this.tick = const Duration(seconds: 1),
  });

  final GoOnline _goOnline;
  final GoOffline _goOffline;
  final PublishDriverLocation _publishLocation;
  final GetRoute _getRoute;
  final AppLogger _logger;

  /// How long the driver takes to set off after accepting.
  final Duration assignDelay;

  /// How long the drive to the pickup takes, however far it is.
  final Duration approachDuration;

  /// The gap between published positions.
  final Duration tick;

  final Map<String, Timer> _timers = {};
  final Map<String, String> _driverIds = {};

  /// Identifies the current run of each ride; a step belongs to a run only
  /// while its token is the stored one.
  final Map<String, Object> _runs = {};

  /// Starts driving [ride] with [driver]. [advance] writes a status change
  /// and throws a `ServerException` when the ride is no longer in `from`
  /// (for example the rider cancelled); [readStatus] reads the ride's status
  /// now. Either one noticing a change stops the driver and takes them
  /// offline.
  void drive({
    required RideModel ride,
    required NearbyDriver driver,
    required RideModel Function(RideStatus from, RideStatus to) advance,
    required RideStatus? Function() readStatus,
  }) {
    stop(ride.id);
    final run = Object();
    _runs[ride.id] = run;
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
      () => unawaited(_setOff(ride, driver, run, online, advance, readStatus)),
    );
  }

  bool _isCurrent(String rideId, Object run) => identical(_runs[rideId], run);

  Future<void> _setOff(
    RideModel ride,
    NearbyDriver driver,
    Object run,
    Future<Result<void>> online,
    RideModel Function(RideStatus from, RideStatus to) advance,
    RideStatus? Function() readStatus,
  ) async {
    _timers.remove(ride.id);
    if (await online case Err()) {
      _logger.warning('Simulated driver could not go online');
    }
    if (!_isCurrent(ride.id, run)) return;
    try {
      advance(RideStatus.accepted, RideStatus.driverArriving);
    } on ServerException {
      stop(ride.id);
      return;
    }
    await _driveToPickup(ride, driver, run, advance, readStatus);
  }

  Future<void> _driveToPickup(
    RideModel ride,
    NearbyDriver driver,
    Object run,
    RideModel Function(RideStatus from, RideStatus to) advance,
    RideStatus? Function() readStatus,
  ) async {
    final pickup = ride.pickup.coordinates;
    final path = await _approachPath(driver.position, pickup);
    if (!_isCurrent(ride.id, run)) return;

    final steps = (approachDuration.inMilliseconds / tick.inMilliseconds)
        .ceil()
        .clamp(1, 1 << 20);
    final length = PolylineMath.lengthMeters(path);
    var step = 0;
    _timers[ride.id] = Timer.periodic(tick, (timer) {
      if (!_isCurrent(ride.id, run)) {
        timer.cancel();
        return;
      }
      if (readStatus() != RideStatus.driverArriving) {
        stop(ride.id);
        return;
      }
      step++;
      final arrived = step >= steps;
      if (arrived) {
        timer.cancel();
        _timers.remove(ride.id);
      }
      final (:point, :bearing) = PolylineMath.pointAt(
        path,
        length * step / steps,
      );
      unawaited(
        _publishThenFinish(
          ride,
          driver,
          run,
          position: arrived ? pickup : point,
          bearing: bearing,
          arrived: arrived,
          advance: advance,
        ),
      );
    });
  }

  Future<void> _publishThenFinish(
    RideModel ride,
    NearbyDriver driver,
    Object run, {
    required Coordinates position,
    required double bearing,
    required bool arrived,
    required RideModel Function(RideStatus from, RideStatus to) advance,
  }) async {
    final result = await _publishLocation(
      DriverLocation(
        driverId: driver.id,
        rideType: ride.rideType,
        position: position,
        bearing: bearing,
      ),
    );
    if (!_isCurrent(ride.id, run)) return;
    if (result is Err) {
      _logger.warning('Simulated driver could not publish its location');
    }
    if (!arrived) return;
    try {
      advance(RideStatus.driverArriving, RideStatus.driverArrived);
    } on ServerException {
      stop(ride.id);
    }
  }

  /// The road from [start] to [pickup], or a straight line when no route can
  /// be found.
  Future<List<Coordinates>> _approachPath(
    Coordinates start,
    Coordinates pickup,
  ) async {
    switch (await _getRoute(RouteParams(from: start, to: pickup))) {
      case Ok(:final value?) when value.points.length >= 2:
        return value.points;
      case Err():
        _logger.warning('Simulated driver could not load its route');
      case Ok():
        break;
    }
    return [start, pickup];
  }

  /// Cancels the pending steps of [rideId] and takes its driver offline.
  void stop(String rideId) {
    _runs.remove(rideId);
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
    _runs.clear();
  }
}
