import 'dart:math' as math;

import 'package:rydr/features/booking/domain/entities/fare_breakdown.dart';
import 'package:rydr/features/booking/domain/entities/promo.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';

/// `base + perKm x km + perMinute x min`, raised to the minimum fare and
/// rounded to the nearest Rs 10, then reduced by an optional promo. All
/// arithmetic is on int paisa and rounds half up.
class FareCalculator {
  const FareCalculator();

  /// Rs 10 in paisa.
  static const roundingStep = 1000;

  /// Throws [ArgumentError] for a negative [distanceMeters] or
  /// [durationSeconds], a flat promo of zero or less, or a percent promo
  /// outside 1 to 100.
  FareBreakdown calculate({
    required int distanceMeters,
    required int durationSeconds,
    required RideTypeRate rate,
    Promo? promo,
  }) {
    if (distanceMeters < 0) {
      throw ArgumentError.value(distanceMeters, 'distanceMeters');
    }
    if (durationSeconds < 0) {
      throw ArgumentError.value(durationSeconds, 'durationSeconds');
    }
    final discountFor = _discountFunction(promo);

    final distanceCharge = (rate.perKm * distanceMeters + 500) ~/ 1000;
    final timeCharge = (rate.perMinute * durationSeconds + 30) ~/ 60;
    final subtotal = rate.baseFare + distanceCharge + timeCharge;
    final minimumApplied = rate.minimumFare > subtotal;
    final raised = math.max(subtotal, rate.minimumFare);
    final fare = ((raised + roundingStep ~/ 2) ~/ roundingStep) * roundingStep;
    final discount = math.min(discountFor(fare), fare);
    return FareBreakdown(
      baseFare: rate.baseFare,
      distanceCharge: distanceCharge,
      timeCharge: timeCharge,
      subtotal: subtotal,
      minimumApplied: minimumApplied,
      fare: fare,
      discount: discount,
      total: fare - discount,
    );
  }

  int Function(int fare) _discountFunction(Promo? promo) => switch (promo) {
    null => (_) => 0,
    FlatPromo(:final amount) =>
      amount > 0
          ? (_) => amount
          : throw ArgumentError.value(amount, 'promo amount'),
    PercentPromo(:final percent) =>
      percent >= 1 && percent <= 100
          ? (fare) => ((fare * percent + 5000) ~/ 10000) * 100
          : throw ArgumentError.value(percent, 'promo percent'),
  };
}
