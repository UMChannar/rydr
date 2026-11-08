import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// One ride type offered for a trip: its fare and how soon a driver can reach
/// the pickup.
final class RideOption extends Equatable {
  const RideOption({
    required this.type,
    required this.fare,
    required this.pickupEta,
  });

  final RideType type;
  final FareBreakdown fare;

  /// Null when no driver of this type is nearby.
  final Duration? pickupEta;

  @override
  List<Object?> get props => [type, fare, pickupEta];
}
