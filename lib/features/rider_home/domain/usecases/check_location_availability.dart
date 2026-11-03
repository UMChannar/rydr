import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';

/// Reads the permission and the device switch without showing any dialog.
class CheckLocationAvailability
    implements UseCase<LocationAvailability, NoParams> {
  const CheckLocationAvailability(this._service, this._logger);

  final LocationService _service;
  final AppLogger _logger;

  @override
  Future<Result<LocationAvailability>> call(NoParams params) => guard(() async {
    final serviceEnabled = await _service.isServiceEnabled();
    final access = await _service.checkPermission();
    return LocationAvailability.from(
      serviceEnabled: serviceEnabled,
      access: access,
    );
  }, logger: _logger);
}
