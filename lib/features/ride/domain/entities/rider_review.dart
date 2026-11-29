import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';

/// The driver's anonymous, one-time rating of the rider. [ratedAt] is UTC.
final class RiderReview extends Equatable {
  const RiderReview({
    required this.stars,
    this.tags = const {},
    required this.ratedAt,
  });

  /// 1 to 5.
  final int stars;
  final Set<RiderTag> tags;
  final DateTime ratedAt;

  @override
  List<Object?> get props => [stars, tags, ratedAt];

  @override
  String toString() => 'RiderReview($stars stars)';
}
