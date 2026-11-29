import 'package:equatable/equatable.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// How many completed trips a rider took with one ride type.
final class RideTypeUsage extends Equatable {
  const RideTypeUsage({required this.rideType, required this.trips});

  final RideType rideType;
  final int trips;

  @override
  List<Object?> get props => [rideType, trips];
}
