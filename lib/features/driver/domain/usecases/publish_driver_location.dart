import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';

/// Writes the position of an online driver.
class PublishDriverLocation implements UseCase<void, DriverLocation> {
  const PublishDriverLocation(this._repository);

  final DriverAvailabilityRepository _repository;

  @override
  Future<Result<void>> call(DriverLocation params) =>
      _repository.publishLocation(params);
}
