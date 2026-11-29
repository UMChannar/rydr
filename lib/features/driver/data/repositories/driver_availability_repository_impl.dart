import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/driver/data/datasources/driver_remote_data_source.dart';
import 'package:rydr/features/driver/data/models/driver_location_model.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';

class DriverAvailabilityRepositoryImpl implements DriverAvailabilityRepository {
  const DriverAvailabilityRepositoryImpl({
    required this._remote,
    required this._clock,
    required this._logger,
  });

  final DriverRemoteDataSource _remote;
  final Clock _clock;
  final AppLogger _logger;

  DriverLocationModel _modelOf(DriverLocation location) =>
      DriverLocationModel.fromEntity(
        location,
        updatedAtMs: _clock.now().millisecondsSinceEpoch,
        isOnline: true,
      );

  @override
  Future<Result<void>> goOnline(DriverLocation location) =>
      guard(() => _remote.setOnline(_modelOf(location)), logger: _logger);

  @override
  Future<Result<void>> publishLocation(DriverLocation location) =>
      guard(() => _remote.updateLocation(_modelOf(location)), logger: _logger);

  @override
  Future<Result<void>> goOffline(String driverId) =>
      guard(() => _remote.setOffline(driverId), logger: _logger);

  @override
  Stream<Result<DriverLocation?>> watchLocation(String driverId) => guardStream(
    () => _remote.watchDriver(driverId).map((model) => model?.toEntity()),
    logger: _logger,
  );

  @override
  Stream<Result<List<OnlineSession>>> watchOnlineSessions(
    String driverId, {
    required DateTime since,
  }) => guardStream(
    () => _remote
        .watchOnlineSessions(driverId, since: since)
        .map((models) => [for (final m in models) m.toEntity()]),
    logger: _logger,
  );
}
