import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// The route of a trip with a priced option per ride type.
final class RideQuote extends Equatable {
  const RideQuote({
    required this.route,
    required this.options,
    required this.quotedAt,
  });

  final TripRoute route;

  /// One option per [RideType], in [RideType.values] order.
  final List<RideOption> options;

  /// When the quote was made, in UTC.
  final DateTime quotedAt;

  RideOption optionFor(RideType type) =>
      options.firstWhere((option) => option.type == type);

  /// When the rider would arrive: the driver reaches the pickup, then drives
  /// the route. Null when no driver of that type is nearby.
  DateTime? arrivalFor(RideOption option) {
    final eta = option.pickupEta;
    if (eta == null) return null;
    return quotedAt.add(eta).add(route.duration);
  }

  @override
  List<Object?> get props => [route, options, quotedAt];
}
