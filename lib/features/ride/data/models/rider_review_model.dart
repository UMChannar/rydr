import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/domain/entities/rider_review.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';

/// A `riderRatings/{rideId}` document: the driver's anonymous rating of the
/// rider. [ratedAtMs] is UTC milliseconds.
class RiderReviewModel extends Equatable {
  const RiderReviewModel({
    required this.stars,
    this.tags = const {},
    required this.ratedAtMs,
  });

  /// Throws a [ServerException] when the map is not a review.
  factory RiderReviewModel.fromMap(Map<String, Object?> map) {
    try {
      final stars = map['stars']! as int;
      if (stars < 1 || stars > 5) throw const ServerException('Bad stars');
      return RiderReviewModel(
        stars: stars,
        tags: {
          for (final tag in map['tags']! as List<Object?>)
            _tagFromStored(tag! as String),
        },
        ratedAtMs: map['ratedAt']! as int,
      );
    } on ServerException {
      rethrow;
    } on Object {
      throw const ServerException('Malformed rider review');
    }
  }

  factory RiderReviewModel.fromEntity(RiderReview review) => RiderReviewModel(
    stars: review.stars,
    tags: review.tags,
    ratedAtMs: review.ratedAt.toUtc().millisecondsSinceEpoch,
  );

  final int stars;
  final Set<RiderTag> tags;
  final int ratedAtMs;

  Map<String, Object?> toMap() => {
    'stars': stars,
    'tags': [for (final tag in tags) _storedTags[tag]!]..sort(),
    'ratedAt': ratedAtMs,
  };

  RiderReview toEntity() => RiderReview(
    stars: stars,
    tags: tags,
    ratedAt: DateTime.fromMillisecondsSinceEpoch(ratedAtMs, isUtc: true),
  );

  @override
  List<Object?> get props => [stars, tags, ratedAtMs];

  @override
  String toString() => 'RiderReviewModel($stars stars)';

  // Explicit, so renaming an enum value can never change stored documents.
  static const _storedTags = {
    RiderTag.polite: 'polite',
    RiderTag.onTime: 'on_time',
    RiderTag.respectful: 'respectful',
  };

  static RiderTag _tagFromStored(String stored) {
    for (final MapEntry(:key, :value) in _storedTags.entries) {
      if (value == stored) return key;
    }
    throw const ServerException('Unknown rider tag');
  }
}
