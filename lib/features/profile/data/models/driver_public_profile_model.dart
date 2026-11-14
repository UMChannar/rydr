import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/profile/data/models/vehicle_model.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// The public part of a driver: `users/{uid}` name, photo and rating with
/// `drivers/{uid}` vehicle and ride type.
class DriverPublicProfileModel {
  const DriverPublicProfileModel({
    required this.id,
    required this.name,
    this.photoUrl,
    this.rating,
    this.phone,
    required this.rideType,
    required this.vehicle,
  });

  factory DriverPublicProfileModel.fromEntity(DriverPublicProfile profile) =>
      DriverPublicProfileModel(
        id: profile.id,
        name: profile.name,
        photoUrl: profile.photoUrl,
        rating: profile.rating,
        phone: profile.phone,
        rideType: profile.rideType,
        vehicle: VehicleModel.fromEntity(profile.vehicle),
      );

  /// Throws a `ServerException` when the document is malformed.
  factory DriverPublicProfileModel.fromMap(
    String id,
    Map<String, Object?> map,
  ) {
    final vehicle = VehicleModel.tryFromMap(map['vehicle']);
    final rideType = RideType.values.asNameMap()[map['rideType']];
    final name = map['name'];
    final photoUrl = map['photoUrl'];
    final rating = map['rating'];
    final phone = map['phone'];
    if (vehicle == null ||
        rideType == null ||
        name is! String ||
        (photoUrl != null && photoUrl is! String) ||
        (rating != null && rating is! num) ||
        (phone != null && phone is! String)) {
      throw const ServerException('Malformed driver profile');
    }
    final trimmedPhone = (phone as String?)?.trim();
    return DriverPublicProfileModel(
      id: id,
      name: name,
      photoUrl: photoUrl as String?,
      rating: (rating as num?)?.toDouble(),
      phone: trimmedPhone == null || trimmedPhone.isEmpty ? null : trimmedPhone,
      rideType: rideType,
      vehicle: vehicle,
    );
  }

  final String id;
  final String name;
  final String? photoUrl;
  final double? rating;
  final String? phone;
  final RideType rideType;
  final VehicleModel vehicle;

  DriverPublicProfile toEntity() => DriverPublicProfile(
    id: id,
    name: name,
    photoUrl: photoUrl,
    rating: rating,
    phone: phone,
    rideType: rideType,
    vehicle: vehicle.toEntity(),
  );

  Map<String, Object?> toMap() => {
    'name': name,
    'photoUrl': photoUrl,
    'rating': rating,
    'phone': phone,
    'rideType': rideType.name,
    'vehicle': vehicle.toMap(),
  };

  /// Omits every field on purpose: the name, phone and plate are personal data.
  @override
  String toString() => 'DriverPublicProfileModel(redacted)';
}
