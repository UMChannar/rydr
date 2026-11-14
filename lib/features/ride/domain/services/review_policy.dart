import 'package:characters/characters.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// The rules for rating a ride. Ratings are one-shot: skipping stores nothing
/// and a rating can never be changed. The comment limit counts visible
/// characters (grapheme clusters), so an emoji counts once.
abstract final class ReviewPolicy {
  static const maxCommentLength = 200;

  /// The tips a rider can pick, in paisa (none, Rs 50, Rs 100, Rs 200).
  static const tipOptions = <int>[0, 5000, 10000, 20000];

  static const _minStars = 1;
  static const _maxStars = 5;

  static ValidationFailure? checkDriverReview({
    required Ride ride,
    required String riderId,
    required int stars,
    required String comment,
    required int tip,
  }) {
    if (ride.status != RideStatus.completed) {
      return const ValidationFailure('Only a completed ride can be rated.');
    }
    if (ride.riderId != riderId) {
      return const ValidationFailure('Only the ride\'s rider can rate it.');
    }
    if (ride.driverReview != null) {
      return const ValidationFailure('This ride has already been rated.');
    }
    if (!_validStars(stars)) {
      return const ValidationFailure('Choose 1 to 5 stars.');
    }
    if (comment.trim().characters.length > maxCommentLength) {
      return const ValidationFailure(
        'Keep your comment to $maxCommentLength characters.',
      );
    }
    if (!tipOptions.contains(tip)) {
      return const ValidationFailure('Choose one of the tip amounts.');
    }
    return null;
  }

  static ValidationFailure? checkRiderReview({
    required Ride ride,
    required String driverId,
    required int stars,
  }) {
    if (ride.status != RideStatus.completed) {
      return const ValidationFailure('Only a completed ride can be rated.');
    }
    if (ride.driverId != driverId) {
      return const ValidationFailure('Only the ride\'s driver can rate it.');
    }
    if (!_validStars(stars)) {
      return const ValidationFailure('Choose 1 to 5 stars.');
    }
    return null;
  }

  static bool _validStars(int stars) =>
      stars >= _minStars && stars <= _maxStars;
}
