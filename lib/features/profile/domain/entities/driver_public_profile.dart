import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/vehicle.dart';

/// What a rider may see of a driver: the card of an assigned driver. Kept
/// apart from [UserProfile] because the driver's CNIC and licence number are
/// private to the driver.
final class DriverPublicProfile extends Equatable {
  const DriverPublicProfile({
    required this.id,
    required this.name,
    this.photoUrl,
    this.rating,
    this.phone,
    required this.rideType,
    required this.vehicle,
  });

  final String id;
  final String name;
  final String? photoUrl;

  /// Out of 5; null for a driver with no ratings yet.
  final double? rating;
  final String? phone;
  final RideType rideType;
  final Vehicle vehicle;

  @override
  List<Object?> get props => [
    id,
    name,
    photoUrl,
    rating,
    phone,
    rideType,
    vehicle,
  ];

  /// Omits every field on purpose: the name, phone and plate are personal data.
  @override
  String toString() => 'DriverPublicProfile(redacted)';
}
