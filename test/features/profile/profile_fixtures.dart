import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/entities/driver_details.dart';
import 'package:rydr/features/profile/domain/entities/profile_draft.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/entities/vehicle.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';

const testProfileNoRole = UserProfile(uid: 'uid-1');
const testProfileRider = UserProfile(uid: 'uid-1', role: UserRole.rider);
const testProfileDriver = UserProfile(uid: 'uid-1', role: UserRole.driver);

const testDriverDetails = DriverDetails(
  cnic: '61101-4829173-5',
  licenceNumber: 'ICT-2019-88214',
  rideType: RideType.economy,
  vehicle: Vehicle(
    make: 'Toyota',
    model: 'Corolla',
    color: VehicleColor.white,
    plate: 'LEB 4821',
  ),
);

const completeRiderProfile = UserProfile(
  uid: 'uid-1',
  role: UserRole.rider,
  name: 'Sara Ahmed',
);

const completeDriverProfile = UserProfile(
  uid: 'uid-1',
  role: UserRole.driver,
  name: 'Imran Khalid',
  driverDetails: testDriverDetails,
);

const validRiderDraft = ProfileDraft(role: UserRole.rider, name: 'Sara Ahmed');

const validDriverDraft = ProfileDraft(
  role: UserRole.driver,
  name: 'Imran Khalid',
  cnic: '61101-4829173-5',
  licenceNumber: 'ICT-2019-88214',
  vehicleMake: 'Toyota',
  vehicleModel: 'Corolla',
  plate: 'LEB 4821',
);

const sampleDriverPublicProfile = DriverPublicProfile(
  id: 'sim-driver-2',
  name: 'Bilal Raza',
  rating: 4.9,
  phone: '+920000000000',
  rideType: RideType.economy,
  vehicle: Vehicle(
    make: 'Suzuki',
    model: 'Cultus',
    color: VehicleColor.white,
    plate: 'ICT / AKD 305',
  ),
);
