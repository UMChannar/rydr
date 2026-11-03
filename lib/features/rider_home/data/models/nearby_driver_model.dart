import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

class NearbyDriverModel {
  const NearbyDriverModel({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.rideType,
  });

  final String id;
  final double latitude;
  final double longitude;
  final double heading;
  final RideType rideType;

  NearbyDriver toEntity() => NearbyDriver(
    id: id,
    position: Coordinates(latitude, longitude),
    bearing: heading,
    rideType: rideType,
  );
}
