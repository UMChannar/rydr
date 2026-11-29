import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';

/// The rider's one-time rating of the driver for a ride. [ratedAt] is UTC.
final class DriverReview extends Equatable {
  const DriverReview({
    required this.stars,
    this.tags = const {},
    this.comment = '',
    required this.ratedAt,
  });

  /// 1 to 5.
  final int stars;
  final Set<DriverTag> tags;

  /// Free text from the rider; empty when none.
  final String comment;
  final DateTime ratedAt;

  @override
  List<Object?> get props => [stars, tags, comment, ratedAt];

  /// Hides the comment: it is free text written by a person.
  @override
  String toString() => 'DriverReview($stars stars)';
}
