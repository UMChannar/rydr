import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_request.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';

class RequestRide implements UseCase<Ride, RideRequest> {
  const RequestRide(this._repository);

  final RideRepository _repository;

  @override
  Future<Result<Ride>> call(RideRequest params) =>
      _repository.requestRide(params);
}
