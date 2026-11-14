import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// A `drivers/{driverId}` document: who is online, where and for which rides.
class DriverLocationModel {
  const DriverLocationModel({
    required this.driverId,
    required this.isOnline,
    required this.rideType,
    required this.latitude,
    required this.longitude,
    required this.heading,
    required this.updatedAtMs,
  });

  factory DriverLocationModel.fromEntity(
    DriverLocation location, {
    required int updatedAtMs,
    required bool isOnline,
  }) => DriverLocationModel(
    driverId: location.driverId,
    isOnline: isOnline,
    rideType: location.rideType,
    latitude: location.position.latitude,
    longitude: location.position.longitude,
    heading: location.bearing,
    updatedAtMs: updatedAtMs,
  );

  /// Throws a `ServerException` when the document is malformed.
  factory DriverLocationModel.fromMap(String id, Map<String, Object?> map) {
    try {
      return DriverLocationModel(
        driverId: id,
        isOnline: map['isOnline']! as bool,
        rideType: RideType.values.byName(map['rideType']! as String),
        latitude: (map['lat']! as num).toDouble(),
        longitude: (map['lng']! as num).toDouble(),
        heading: (map['heading']! as num).toDouble(),
        updatedAtMs: map['updatedAt']! as int,
      );
    } on Object {
      // TypeError and ArgumentError messages can quote the document.
      throw const ServerException('Malformed driver document');
    }
  }

  final String driverId;
  final bool isOnline;
  final RideType rideType;
  final double latitude;
  final double longitude;
  final double heading;

  /// UTC milliseconds.
  final int updatedAtMs;

  DriverLocation toEntity() => DriverLocation(
    driverId: driverId,
    rideType: rideType,
    position: Coordinates(latitude, longitude),
    bearing: heading,
  );

  Map<String, Object?> toMap() => {
    'isOnline': isOnline,
    'rideType': rideType.name,
    'lat': latitude,
    'lng': longitude,
    'heading': heading,
    'updatedAt': updatedAtMs,
  };

  /// Omits the id and position on purpose: they are personal data.
  @override
  String toString() => 'DriverLocationModel(redacted)';
}
