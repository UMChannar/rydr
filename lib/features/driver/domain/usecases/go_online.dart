import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';

/// Marks the driver online at their current position.
class GoOnline implements UseCase<void, DriverLocation> {
  const GoOnline(this._repository);

  final DriverAvailabilityRepository _repository;

  @override
  Future<Result<void>> call(DriverLocation params) =>
      _repository.goOnline(params);
}
