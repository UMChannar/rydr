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
import 'package:rydr/features/ride/data/datasources/already_rated_exception.dart';
import 'package:rydr/features/ride/data/datasources/ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/rider_review.dart';
import 'package:rydr/features/ride/domain/services/review_policy.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver_params.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider_params.dart';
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

  static const _alreadyRated = ValidationFailure(
    'This ride has already been rated.',
  );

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

  @override
  Future<Result<Ride>> rateDriver(RateDriverParams params) async {
    try {
      final current = await _remote.getRide(params.rideId);
      if (current == null) {
        return const Err(ValidationFailure('Ride not found'));
      }
      final ride = current.toEntity();
      final invalid = ReviewPolicy.checkDriverReview(
        ride: ride,
        riderId: params.riderId,
        stars: params.stars,
        comment: params.comment,
        tip: params.tip,
      );
      if (invalid != null) return Err(invalid);
      final review = DriverReviewModel.fromEntity(
        DriverReview(
          stars: params.stars,
          tags: params.tags,
          comment: params.comment.trim(),
          ratedAt: _clock.now(),
        ),
      );
      final updated = await _remote.setDriverReview(
        params.rideId,
        review: review,
        tip: params.tip,
      );
      return Ok(updated.toEntity());
    } on AlreadyRatedException {
      return const Err(_alreadyRated);
    } on Object catch (error, stackTrace) {
      return Err(mapErrorToFailure(error, stackTrace, logger: _logger));
    }
  }

  @override
  Future<Result<void>> rateRider(RateRiderParams params) async {
    try {
      final current = await _remote.getRide(params.rideId);
      if (current == null) {
        return const Err(ValidationFailure('Ride not found'));
      }
      final invalid = ReviewPolicy.checkRiderReview(
        ride: current.toEntity(),
        driverId: params.driverId,
        stars: params.stars,
      );
      if (invalid != null) return Err(invalid);
      final review = RiderReviewModel.fromEntity(
        RiderReview(
          stars: params.stars,
          tags: params.tags,
          ratedAt: _clock.now(),
        ),
      );
      await _remote.setRiderReview(
        params.rideId,
        driverId: params.driverId,
        review: review,
      );
      return const Ok(null);
    } on AlreadyRatedException {
      return const Err(_alreadyRated);
    } on Object catch (error, stackTrace) {
      return Err(mapErrorToFailure(error, stackTrace, logger: _logger));
    }
  }
}
