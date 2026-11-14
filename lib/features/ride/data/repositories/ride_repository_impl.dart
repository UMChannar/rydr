import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/cancellation_policy.dart';
import 'package:rydr/features/ride/domain/services/ride_state_machine.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:uuid/uuid.dart';

class RideRepositoryImpl implements RideRepository {
  const RideRepositoryImpl({
    required this._remote,
    required this._uuid,
    required this._clock,
    required this._logger,
  });

  final RideRemoteDataSource _remote;
  final Uuid _uuid;
  final Clock _clock;
  final AppLogger _logger;

  @override
  Future<Result<Ride>> requestRide(RideRequest request) => guard(() async {
    // The client picks the doc id (uuid v4), as the Firestore version will.
    final model = RideModel.fromRequest(
      request,
      id: _uuid.v4(),
      requestedAt: _clock.now(),
    );
    await _remote.createRide(model);
    return model.toEntity();
  }, logger: _logger);

  @override
  Future<Result<Ride>> changeStatus(
    String rideId,
    RideStatus to, {
    CancelReason? reason,
    String? driverId,
  }) async {
    try {
      final current = await _remote.getRide(rideId);
      if (current == null) throw const ServerException('Ride not found');
      if (reason != null &&
          to != RideStatus.cancelledByRider &&
          to != RideStatus.cancelledByDriver) {
        return const Err(
          ValidationFailure('A cancellation reason requires a cancelled ride.'),
        );
      }
      if (to == RideStatus.accepted && driverId == null) {
        return const Err(
          ValidationFailure('An accepted ride needs a driver.'),
        );
      }
      if (to != RideStatus.accepted && driverId != null) {
        return const Err(
          ValidationFailure('Only an accepted ride takes a driver.'),
        );
      }
      if (!RideStateMachine.canTransition(current.status, to)) {
        return const Err(
          ValidationFailure('This ride can no longer be changed.'),
        );
      }
      return await _update(
        rideId,
        from: current.status,
        to: to,
        reason: reason,
        driverId: driverId,
        mayRetry: true,
      );
    } on Object catch (error, stackTrace) {
      return Err(mapErrorToFailure(error, stackTrace, logger: _logger));
    }
  }

  /// Writes the change; when another writer moved the ride first, retries once
  /// from the new status, but only if the rider would see the same fee.
  Future<Result<Ride>> _update(
    String rideId, {
    required RideStatus from,
    required RideStatus to,
    required CancelReason? reason,
    required String? driverId,
    required bool mayRetry,
  }) async {
    try {
      final updated = await _remote.updateStatus(
        rideId,
        from: from,
        to: to,
        cancelReason: reason,
        driverId: driverId,
      );
      return Ok(updated.toEntity());
    } on Object catch (error, stackTrace) {
      final failure = mapErrorToFailure(error, stackTrace, logger: _logger);
      try {
        final latest = await _remote.getRide(rideId);
        if (latest != null && latest.status != from) {
          if (mayRetry && _isSafeRetry(from, latest.status, to)) {
            return await _update(
              rideId,
              from: latest.status,
              to: to,
              reason: reason,
              driverId: driverId,
              mayRetry: false,
            );
          }
          return const Err(
            ValidationFailure('This ride can no longer be changed.'),
          );
        }
      } on Object catch (readError, readStackTrace) {
        logFailure(_logger, 'Ride reread failed', readError, readStackTrace);
      }
      return Err(failure);
    }
  }

  static bool _isSafeRetry(RideStatus from, RideStatus latest, RideStatus to) =>
      RideStateMachine.canTransition(latest, to) &&
      CancellationPolicy.feeFor(latest) == CancellationPolicy.feeFor(from);

  @override
  Stream<Result<Ride?>> watchRide(String id) => guardStream(
    () => _remote.watchRide(id).map((model) => model?.toEntity()),
    logger: _logger,
  );

  @override
  Stream<Result<List<Ride>>> watchOpenRequests(OpenRideRequestsQuery query) =>
      guardStream(
        () => _remote
            .watchOpenRequests(
              center: query.center,
              rideType: query.rideType,
              radiusMeters: query.radiusMeters,
            )
            .map((models) => [for (final m in models) m.toEntity()]),
        logger: _logger,
      );
}
