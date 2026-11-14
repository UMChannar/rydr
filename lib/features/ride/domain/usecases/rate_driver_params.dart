import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';

final class RateDriverParams extends Equatable {
  const RateDriverParams({
    required this.rideId,
    required this.riderId,
    required this.stars,
    this.tags = const {},
    this.comment = '',
    this.tip = 0,
  });
  final String rideId;

  /// The rider making the rating; must own the ride.
  final String riderId;
  final int stars;
  final Set<DriverTag> tags;
  final String comment;

  /// Paisa; one of the preset tips.
  final int tip;

  @override
  List<Object?> get props => [rideId, riderId, stars, tags, comment, tip];

  /// Hides the ride and rider ids and the comment.
  @override
  String toString() => 'RateDriverParams(redacted)';
}
