import 'package:rydr/core/error/guard.dart';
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
  Stream<Result<Ride?>> watchRide(String id) => guardStream(
    () => _remote.watchRide(id).map((model) => model?.toEntity()),
    logger: _logger,
  );
}
