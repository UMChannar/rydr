import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';

/// The raw text of the profile form, before validation and normalisation.
class ProfileDraft extends Equatable {
  const ProfileDraft({
    this.role,
    this.name = '',
    this.email = '',
    this.cnic = '',
    this.licenceNumber = '',
    this.vehicleMake = '',
    this.vehicleModel = '',
    this.plate = '',
    this.rideType = RideType.economy,
    this.vehicleColor = VehicleColor.white,
    this.newPhotoPath,
  });

  /// Starts a draft from the stored profile, so a half-finished or older
  /// profile keeps its values.
  factory ProfileDraft.fromProfile(UserProfile profile) {
    final driver = profile.driverDetails;
    return ProfileDraft(
      role: profile.role,
      name: profile.name ?? '',
      email: profile.email ?? '',
      cnic: driver?.cnic ?? '',
      licenceNumber: driver?.licenceNumber ?? '',
      vehicleMake: driver?.vehicle.make ?? '',
      vehicleModel: driver?.vehicle.model ?? '',
      plate: driver?.vehicle.plate ?? '',
      rideType: driver?.rideType ?? RideType.economy,
      vehicleColor: driver?.vehicle.color ?? VehicleColor.white,
    );
  }

  final UserRole? role;
  final String name;
  final String email;
  final String cnic;
  final String licenceNumber;
  final String vehicleMake;
  final String vehicleModel;
  final String plate;
  final RideType rideType;
  final VehicleColor vehicleColor;

  /// A freshly picked photo file that is not stored yet.
  final String? newPhotoPath;

  ProfileDraft copyWith({
    String? name,
    String? email,
    String? cnic,
    String? licenceNumber,
    String? vehicleMake,
    String? vehicleModel,
    String? plate,
    RideType? rideType,
    VehicleColor? vehicleColor,
    String? newPhotoPath,
    bool clearNewPhotoPath = false,
  }) => ProfileDraft(
    role: role,
    name: name ?? this.name,
    email: email ?? this.email,
    cnic: cnic ?? this.cnic,
    licenceNumber: licenceNumber ?? this.licenceNumber,
    vehicleMake: vehicleMake ?? this.vehicleMake,
    vehicleModel: vehicleModel ?? this.vehicleModel,
    plate: plate ?? this.plate,
    rideType: rideType ?? this.rideType,
    vehicleColor: vehicleColor ?? this.vehicleColor,
    newPhotoPath: clearNewPhotoPath ? null : newPhotoPath ?? this.newPhotoPath,
  );

  @override
  List<Object?> get props => [
    role,
    name,
    email,
    cnic,
    licenceNumber,
    vehicleMake,
    vehicleModel,
    plate,
    rideType,
    vehicleColor,
    newPhotoPath,
  ];
}
