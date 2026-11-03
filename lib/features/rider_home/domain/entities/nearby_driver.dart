import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

class NearbyDriver extends Equatable {
  const NearbyDriver({
    required this.id,
    required this.position,
    required this.bearing,
    required this.rideType,
  });

  final String id;
  final Coordinates position;

  /// Degrees clockwise from north, 0..360.
  final double bearing;
  final RideType rideType;

  @override
  List<Object?> get props => [id, position, bearing, rideType];
}
