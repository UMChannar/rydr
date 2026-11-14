import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/ride_state_machine.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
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
      if ((to == RideStatus.accepted) != (driverId != null)) {
        return const Err(
          ValidationFailure('An accepted ride needs a driver.'),
        );
      }
      if (!RideStateMachine.canTransition(current.status, to)) {
        return const Err(
          ValidationFailure('This ride can no longer be changed.'),
        );
      }
      try {
        final updated = await _remote.updateStatus(
          rideId,
          from: current.status,
          to: to,
          cancelReason: reason,
          driverId: driverId,
        );
        return Ok(updated.toEntity());
      } on Object catch (error, stackTrace) {
        final failure = mapErrorToFailure(error, stackTrace, logger: _logger);
        try {
          final latest = await _remote.getRide(rideId);
          if (latest != null && latest.status != current.status) {
            return const Err(
              ValidationFailure('This ride can no longer be changed.'),
            );
          }
        } on Object catch (readError, readStackTrace) {
          logFailure(_logger, 'Ride reread failed', readError, readStackTrace);
        }
        return Err(failure);
      }
    } on Object catch (error, stackTrace) {
      return Err(mapErrorToFailure(error, stackTrace, logger: _logger));
    }
  }

  @override
  Stream<Result<Ride?>> watchRide(String id) => guardStream(
    () => _remote.watchRide(id).map((model) => model?.toEntity()),
    logger: _logger,
  );
}
