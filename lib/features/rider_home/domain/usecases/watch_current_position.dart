import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';

class WatchCurrentPosition implements StreamUseCase<Coordinates, NoParams> {
  const WatchCurrentPosition(this._service, this._logger);

  final LocationService _service;
  final AppLogger _logger;

  @override
  Stream<Result<Coordinates>> call(NoParams params) =>
      guardStream(_service.watchPosition, logger: _logger);
}
