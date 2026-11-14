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
/// in the driver store, drives them to the pickup, waits, drives the trip to
/// the drop-off and moves the ride on at each stage. Each ride has its own
/// run, so a ride that ends can be stopped, and a step that was waiting when
/// it stopped does nothing when it wakes up.
class SimulatedTripDriver {
  SimulatedTripDriver({
    required this._goOnline,
    required this._goOffline,
    required this._publishLocation,
    required this._getRoute,
    required this._logger,
    this.assignDelay = const Duration(seconds: 2),
    this.approachDuration = const Duration(seconds: 15),
    this.pickupWait = const Duration(seconds: 8),
    this.tripDuration = const Duration(seconds: 25),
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

  /// How long the driver waits at the pickup before the trip starts.
  final Duration pickupWait;

  /// How long the trip to the drop-off takes, however far it is.
  final Duration tripDuration;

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
    _walk(
      ride,
      driver,
      run,
      path: path,
      duration: approachDuration,
      expected: RideStatus.driverArriving,
      end: pickup,
      readStatus: readStatus,
      onEnd: () {
        try {
          advance(RideStatus.driverArriving, RideStatus.driverArrived);
        } on ServerException {
          stop(ride.id);
          return;
        }
        _timers[ride.id] = Timer(
          pickupWait,
          () => unawaited(_startTrip(ride, driver, run, advance, readStatus)),
        );
      },
    );
  }

  Future<void> _startTrip(
    RideModel ride,
    NearbyDriver driver,
    Object run,
    RideModel Function(RideStatus from, RideStatus to) advance,
    RideStatus? Function() readStatus,
  ) async {
    _timers.remove(ride.id);
    if (readStatus() != RideStatus.driverArrived) {
      stop(ride.id);
      return;
    }
    try {
      advance(RideStatus.driverArrived, RideStatus.inProgress);
    } on ServerException {
      stop(ride.id);
      return;
    }
    final dropoff = ride.dropoff.coordinates;
    final points = ride.route.points;
    _walk(
      ride,
      driver,
      run,
      path: points.length >= 2 ? points : [ride.pickup.coordinates, dropoff],
      duration: tripDuration,
      expected: RideStatus.inProgress,
      end: dropoff,
      readStatus: readStatus,
      onEnd: () {
        try {
          advance(RideStatus.inProgress, RideStatus.completed);
        } on ServerException {
          // Another writer moved the ride; either way the drive is over.
        }
        stop(ride.id);
      },
    );
  }

  /// Publishes a position every [tick] along [path], reaching [end] exactly
  /// after [duration], then calls [onEnd]. Stops when the run is replaced or
  /// the ride is no longer in [expected].
  void _walk(
    RideModel ride,
    NearbyDriver driver,
    Object run, {
    required List<Coordinates> path,
    required Duration duration,
    required RideStatus expected,
    required Coordinates end,
    required RideStatus? Function() readStatus,
    required void Function() onEnd,
  }) {
    final steps = (duration.inMilliseconds / tick.inMilliseconds).ceil().clamp(
      1,
      1 << 20,
    );
    final length = PolylineMath.lengthMeters(path);
    var step = 0;
    _timers[ride.id] = Timer.periodic(tick, (timer) {
      if (!_isCurrent(ride.id, run)) {
        timer.cancel();
        return;
      }
      if (readStatus() != expected) {
        stop(ride.id);
        return;
      }
      step++;
      final last = step >= steps;
      if (last) {
        timer.cancel();
        _timers.remove(ride.id);
      }
      final (:point, :bearing) = PolylineMath.pointAt(
        path,
        length * step / steps,
      );
      unawaited(
        _publishThen(
          ride,
          driver,
          run,
          position: last ? end : point,
          bearing: bearing,
          onEnd: last ? onEnd : null,
        ),
      );
    });
  }

  Future<void> _publishThen(
    RideModel ride,
    NearbyDriver driver,
    Object run, {
    required Coordinates position,
    required double bearing,
    required void Function()? onEnd,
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
    onEnd?.call();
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
