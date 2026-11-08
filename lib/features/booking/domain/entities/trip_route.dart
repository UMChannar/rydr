import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

/// A drivable route between two points. Named TripRoute so it does not clash
/// with Flutter's `Route`.
final class TripRoute extends Equatable {
  const TripRoute({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.points,
  });

  final int distanceMeters;
  final int durationSeconds;

  /// The path from the start to the end, in order.
  final List<Coordinates> points;

  Duration get duration => Duration(seconds: durationSeconds);

  @override
  List<Object?> get props => [distanceMeters, durationSeconds, points];
}
