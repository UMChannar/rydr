import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/accept_ride_params.dart';

class AcceptRide implements UseCase<Ride, AcceptRideParams> {
  const AcceptRide(this._repository);
  final RideRepository _repository;

  @override
  Future<Result<Ride>> call(AcceptRideParams params) =>
      _repository.changeStatus(
        params.rideId,
        RideStatus.accepted,
        driverId: params.driverId,
      );
}
