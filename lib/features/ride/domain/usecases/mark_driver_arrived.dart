import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';

/// The driver reached the pickup of the ride with this id.
class MarkDriverArrived implements UseCase<Ride, String> {
  const MarkDriverArrived(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<Ride>> call(String params) =>
      _repository.changeStatus(params, RideStatus.driverArrived);
}
