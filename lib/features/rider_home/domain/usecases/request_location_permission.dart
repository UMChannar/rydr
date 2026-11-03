import 'package:rydr/core/error/guard.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';

/// Shows the system permission dialog. With the device switch off there is
/// nothing to ask for, so it reports serviceDisabled without asking.
class RequestLocationPermission
    implements UseCase<LocationAvailability, NoParams> {
  const RequestLocationPermission(this._service, this._logger);

  final LocationService _service;
  final AppLogger _logger;

  @override
  Future<Result<LocationAvailability>> call(NoParams params) => guard(() async {
    if (!await _service.isServiceEnabled()) {
      return LocationAvailability.serviceDisabled;
    }
    final access = await _service.requestPermission();
    return LocationAvailability.from(serviceEnabled: true, access: access);
  }, logger: _logger);
}
