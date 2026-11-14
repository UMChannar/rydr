import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';

/// Follows one driver's position by their id. Null means the driver has no
/// location document.
class WatchDriverLocation implements StreamUseCase<DriverLocation?, String> {
  const WatchDriverLocation(this._repository);

  final DriverAvailabilityRepository _repository;

  @override
  Stream<Result<DriverLocation?>> call(String params) =>
      _repository.watchLocation(params);
}
