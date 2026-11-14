import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';

class CancelRide implements UseCase<Ride, CancelRideParams> {
  const CancelRide(this._repository);
  final RideRepository _repository;

  @override
  Future<Result<Ride>> call(CancelRideParams params) =>
      _repository.changeStatus(
        params.rideId,
        RideStatus.cancelledByRider,
        reason: params.reason,
      );
}

final class CancelRideParams extends Equatable {
  const CancelRideParams({required this.rideId, required this.reason});
  final String rideId;
  final CancelReason reason;

  @override
  List<Object?> get props => [rideId, reason];

  @override
  String toString() => 'CancelRideParams(redacted)';
}
