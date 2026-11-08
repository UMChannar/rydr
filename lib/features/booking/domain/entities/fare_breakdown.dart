import 'package:equatable/equatable.dart';

/// How a fare was worked out. Every amount is an int in paisa.
final class FareBreakdown extends Equatable {
  const FareBreakdown({
    required this.baseFare,
    required this.distanceCharge,
    required this.timeCharge,
    required this.subtotal,
    required this.minimumApplied,
    required this.fare,
    required this.discount,
    required this.total,
  });

  final int baseFare;
  final int distanceCharge;
  final int timeCharge;

  /// Base fare plus both charges, before the minimum and rounding.
  final int subtotal;

  /// Whether the minimum fare was higher than the [subtotal].
  final bool minimumApplied;

  /// The fare after the minimum and rounding to Rs 10, before any promo.
  final int fare;

  /// What the promo takes off [fare].
  final int discount;

  /// What the rider pays: [fare] minus [discount].
  final int total;

  @override
  List<Object?> get props => [
    baseFare,
    distanceCharge,
    timeCharge,
    subtotal,
    minimumApplied,
    fare,
    discount,
    total,
  ];
}
