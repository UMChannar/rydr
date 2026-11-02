import 'package:rydr/features/profile/data/models/vehicle_model.dart';
import 'package:rydr/features/profile/domain/entities/driver_details.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

class DriverDetailsModel {
  const DriverDetailsModel({
    required this.cnic,
    required this.licenceNumber,
    required this.rideType,
    required this.vehicle,
  });

  factory DriverDetailsModel.fromEntity(DriverDetails details) =>
      DriverDetailsModel(
        cnic: details.cnic,
        licenceNumber: details.licenceNumber,
        rideType: details.rideType,
        vehicle: VehicleModel.fromEntity(details.vehicle),
      );

  /// Null on any bad field or unknown ride type. Never throws.
  static DriverDetailsModel? tryFromMap(Object? raw) {
    if (raw is! Map) return null;
    final cnic = raw['cnic'];
    final licence = raw['licenceNumber'];
    final rideType = raw['rideType'];
    if (cnic is! String || licence is! String || rideType is! String) {
      return null;
    }
    final parsedRideType = RideType.values.asNameMap()[rideType];
    final vehicle = VehicleModel.tryFromMap(raw['vehicle']);
    if (parsedRideType == null || vehicle == null) return null;
    return DriverDetailsModel(
      cnic: cnic,
      licenceNumber: licence,
      rideType: parsedRideType,
      vehicle: vehicle,
    );
  }

  final String cnic;
  final String licenceNumber;
  final RideType rideType;
  final VehicleModel vehicle;

  DriverDetails toEntity() => DriverDetails(
    cnic: cnic,
    licenceNumber: licenceNumber,
    rideType: rideType,
    vehicle: vehicle.toEntity(),
  );

  Map<String, dynamic> toMap() => {
    'cnic': cnic,
    'licenceNumber': licenceNumber,
    'rideType': rideType.name,
    'vehicle': vehicle.toMap(),
  };
}
