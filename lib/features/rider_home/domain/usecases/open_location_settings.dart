import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';

/// Ok(false) means the system could not open the settings screen.
class OpenLocationSettings implements UseCase<bool, LocationSettingsTarget> {
  const OpenLocationSettings(this._service, this._logger);

  final LocationService _service;
  final AppLogger _logger;

  @override
  Future<Result<bool>> call(LocationSettingsTarget params) => guard(
    () => switch (params) {
      LocationSettingsTarget.app => _service.openAppSettings(),
      LocationSettingsTarget.device => _service.openLocationSettings(),
    },
    logger: _logger,
  );
}
