import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// The rate of every ride type. All amounts are in paisa.
final class FareConfig extends Equatable {
  /// [rates] must hold every [RideType].
  FareConfig(Map<RideType, RideTypeRate> rates)
    : assert(
        RideType.values.every(rates.containsKey),
        'a rate is required for every ride type',
      ),
      rates = Map.unmodifiable(rates);

  /// Used when no config could be loaded, so fares still show offline.
  static final FareConfig defaults = FareConfig(const {
    RideType.bike: RideTypeRate(
      baseFare: 6000,
      perKm: 2000,
      perMinute: 300,
      minimumFare: 10000,
    ),
    RideType.economy: RideTypeRate(
      baseFare: 12000,
      perKm: 4500,
      perMinute: 600,
      minimumFare: 20000,
    ),
    RideType.comfort: RideTypeRate(
      baseFare: 19000,
      perKm: 7000,
      perMinute: 800,
      minimumFare: 30000,
    ),
  });

  final Map<RideType, RideTypeRate> rates;

  RideTypeRate rateFor(RideType type) => rates[type]!;

  @override
  List<Object?> get props => [rates];
}
