import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/rider_home/data/datasources/nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/repositories/nearby_drivers_repository.dart';

class NearbyDriversRepositoryImpl implements NearbyDriversRepository {
  const NearbyDriversRepositoryImpl({
    required this._remote,
    required this._logger,
  });

  final NearbyDriversRemoteDataSource _remote;
  final AppLogger _logger;

  @override
  Stream<Result<List<NearbyDriver>>> watchNearbyDrivers(Coordinates center) =>
      guardStream(
        () => _remote
            .watchNearbyDrivers(center)
            .map(
              (models) => [for (final model in models) model.toEntity()],
            ),
        logger: _logger,
      );
}
