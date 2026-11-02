import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/vehicle.dart';

class DriverDetails extends Equatable {
  const DriverDetails({
    required this.cnic,
    required this.licenceNumber,
    required this.rideType,
    required this.vehicle,
  });

  final String cnic;
  final String licenceNumber;
  final RideType rideType;
  final Vehicle vehicle;

  DriverDetails copyWith({
    String? cnic,
    String? licenceNumber,
    RideType? rideType,
    Vehicle? vehicle,
  }) => DriverDetails(
    cnic: cnic ?? this.cnic,
    licenceNumber: licenceNumber ?? this.licenceNumber,
    rideType: rideType ?? this.rideType,
    vehicle: vehicle ?? this.vehicle,
  );

  @override
  List<Object?> get props => [cnic, licenceNumber, rideType, vehicle];
}
