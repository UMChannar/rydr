import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';

/// The `driverReview` field of a `rides/{id}` document. [ratedAtMs] is UTC
/// milliseconds, which the Firebase swap turns into a server timestamp.
class DriverReviewModel extends Equatable {
  const DriverReviewModel({
    required this.stars,
    this.tags = const {},
    this.comment = '',
    required this.ratedAtMs,
  });

  /// Throws a [ServerException] when the map is not a review.
  factory DriverReviewModel.fromMap(Map<String, Object?> map) {
    try {
      final stars = map['stars']! as int;
      if (stars < 1 || stars > 5) throw const ServerException('Bad stars');
      return DriverReviewModel(
        stars: stars,
        tags: {
          for (final tag in map['tags']! as List<Object?>)
            _tagFromStored(tag! as String),
        },
        comment: map['comment']! as String,
        ratedAtMs: map['ratedAt']! as int,
      );
    } on ServerException {
      rethrow;
    } on Object {
      // TypeError messages can quote the document, which holds a comment.
      throw const ServerException('Malformed driver review');
    }
  }

  factory DriverReviewModel.fromEntity(DriverReview review) =>
      DriverReviewModel(
        stars: review.stars,
        tags: review.tags,
        comment: review.comment,
        ratedAtMs: review.ratedAt.toUtc().millisecondsSinceEpoch,
      );

  final int stars;
  final Set<DriverTag> tags;
  final String comment;
  final int ratedAtMs;

  Map<String, Object?> toMap() => {
    'stars': stars,
    'tags': [for (final tag in tags) _storedTags[tag]!]..sort(),
    'comment': comment,
    'ratedAt': ratedAtMs,
  };

  DriverReview toEntity() => DriverReview(
    stars: stars,
    tags: tags,
    comment: comment,
    ratedAt: DateTime.fromMillisecondsSinceEpoch(ratedAtMs, isUtc: true),
  );

  @override
  List<Object?> get props => [stars, tags, comment, ratedAtMs];

  /// Hides the comment: it is free text written by a person.
  @override
  String toString() => 'DriverReviewModel($stars stars)';

  // Explicit, so renaming an enum value can never change stored documents.
  static const _storedTags = {
    DriverTag.cleanCar: 'clean_car',
    DriverTag.polite: 'polite',
    DriverTag.safeDriving: 'safe_driving',
  };

  static DriverTag _tagFromStored(String stored) {
    for (final MapEntry(:key, :value) in _storedTags.entries) {
      if (value == stored) return key;
    }
    throw const ServerException('Unknown driver tag');
  }
}
