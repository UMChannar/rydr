import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride_history/domain/entities/daily_spend.dart';
import 'package:rydr/features/ride_history/domain/entities/ride_type_usage.dart';
import 'package:rydr/features/ride_history/domain/entities/top_destination.dart';

/// A rider's last 30 days: [spent] and [trips] (completed rides only, tips
/// included), the last 7 days as [daily] bars, and the favourites.
final class RiderSpendSummary extends Equatable {
  const RiderSpendSummary({
    required this.spent,
    required this.trips,
    required this.daily,
    this.topRideType,
    this.topDestinations = const [],
  });

  /// In minor units.
  final int spent;
  final int trips;

  /// The last 7 days, oldest first, today last.
  final List<DailySpend> daily;

  /// Null when there are no trips.
  final RideTypeUsage? topRideType;

  /// Most visited first, at most three.
  final List<TopDestination> topDestinations;

  @override
  List<Object?> get props => [
    spent,
    trips,
    daily,
    topRideType,
    topDestinations,
  ];

  /// Omits the destinations on purpose: they are personal data.
  @override
  String toString() => 'RiderSpendSummary(trips: $trips)';
}
