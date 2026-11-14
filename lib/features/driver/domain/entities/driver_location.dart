import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// Where an online driver is, and which kind of rides they take.
final class DriverLocation extends Equatable {
  const DriverLocation({
    required this.driverId,
    required this.rideType,
    required this.position,
    required this.bearing,
  });

  final String driverId;
  final RideType rideType;
  final Coordinates position;

  /// Degrees clockwise from north, 0..360.
  final double bearing;

  @override
  List<Object?> get props => [driverId, rideType, position, bearing];

  /// Omits the ids and position on purpose: they are personal data and must
  /// not reach logs or error messages.
  @override
  String toString() => 'DriverLocation(redacted)';
}
