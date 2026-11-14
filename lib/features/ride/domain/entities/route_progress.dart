import 'package:equatable/equatable.dart';

/// How far along a route a position is.
final class RouteProgress extends Equatable {
  const RouteProgress({
    required this.fraction,
    required this.remainingMeters,
    required this.remaining,
  });

  /// Share of the route's length already covered, 0..1.
  final double fraction;
  final double remainingMeters;

  /// Time left, scaled from the route's estimated duration.
  final Duration remaining;

  @override
  List<Object?> get props => [fraction, remainingMeters, remaining];
}
