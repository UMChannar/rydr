import 'package:equatable/equatable.dart';

final class AcceptRideParams extends Equatable {
  const AcceptRideParams({required this.rideId, required this.driverId});
  final String rideId;
  final String driverId;

  @override
  List<Object?> get props => [rideId, driverId];

  @override
  String toString() => 'AcceptRideParams(redacted)';
}
