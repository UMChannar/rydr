import 'package:equatable/equatable.dart';

/// What one ride type charges. Every amount is an int in minor units (paisa);
/// money is never a double.
final class RideTypeRate extends Equatable {
  const RideTypeRate({
    required this.baseFare,
    required this.perKm,
    required this.perMinute,
    required this.minimumFare,
  });

  /// Charged on every ride.
  final int baseFare;

  /// Paisa per kilometre.
  final int perKm;

  /// Paisa per minute.
  final int perMinute;

  /// The least a ride costs before any promo.
  final int minimumFare;

  @override
  List<Object?> get props => [baseFare, perKm, perMinute, minimumFare];
}
