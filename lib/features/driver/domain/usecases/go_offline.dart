import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';

/// Marks the driver offline.
class GoOffline implements UseCase<void, String> {
  const GoOffline(this._repository);

  final DriverAvailabilityRepository _repository;

  @override
  Future<Result<void>> call(String params) => _repository.goOffline(params);
}
