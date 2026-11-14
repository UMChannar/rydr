import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/data/datasources/driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/repositories/driver_directory_repository.dart';

class DriverDirectoryRepositoryImpl implements DriverDirectoryRepository {
  const DriverDirectoryRepositoryImpl({
    required this._remote,
    required this._logger,
  });

  final DriverDirectoryRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Future<Result<DriverPublicProfile?>> getDriver(String driverId) => guard(
    () async => (await _remote.getDriver(driverId))?.toEntity(),
    logger: _logger,
  );
}
