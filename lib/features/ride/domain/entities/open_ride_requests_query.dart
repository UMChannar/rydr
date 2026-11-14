import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// Which open ride requests a driver wants to see: those of one [rideType]
/// whose pickup is within [radiusMeters] of [center].
final class OpenRideRequestsQuery extends Equatable {
  const OpenRideRequestsQuery({
    required this.center,
    required this.rideType,
    this.radiusMeters = defaultRadiusMeters,
  });

  static const double defaultRadiusMeters = 5000;

  final Coordinates center;
  final RideType rideType;
  final double radiusMeters;

  @override
  List<Object?> get props => [center, rideType, radiusMeters];

  /// Omits the centre on purpose: a location is personal data.
  @override
  String toString() => 'OpenRideRequestsQuery(${rideType.name})';
}
