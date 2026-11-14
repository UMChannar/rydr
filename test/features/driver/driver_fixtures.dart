import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

const sampleDriverId = 'driver-1';

const sampleDriverLocation = DriverLocation(
  driverId: sampleDriverId,
  rideType: RideType.economy,
  position: Coordinates(33.7, 73.05),
  bearing: 90,
);
