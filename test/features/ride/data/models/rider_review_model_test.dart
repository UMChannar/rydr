import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/data/models/rider_review_model.dart';
import 'package:rydr/features/ride/domain/entities/rider_review.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';

void main() {
  final review = RiderReview(
    stars: 5,
    tags: const {RiderTag.onTime, RiderTag.respectful},
    ratedAt: DateTime.utc(2026, 11, 8, 15),
  );

  test('round trips through the map and the entity', () {
    final model = RiderReviewModel.fromEntity(review);
    final restored = RiderReviewModel.fromMap(model.toMap());
    expect(restored, model);
    expect(restored.toEntity(), review);
  });

  test('stores snake_case tags, no comment, UTC milliseconds', () {
    final map = RiderReviewModel.fromEntity(review).toMap();
    expect(map['tags'], ['on_time', 'respectful']);
    expect(map.containsKey('comment'), isFalse);
    expect(
      map['ratedAt'],
      DateTime.utc(2026, 11, 8, 15).millisecondsSinceEpoch,
    );
  });

  test('every tag has a stored name that reads back', () {
    const stored = {
      RiderTag.polite: 'polite',
      RiderTag.onTime: 'on_time',
      RiderTag.respectful: 'respectful',
    };
    expect(stored.keys, unorderedEquals(RiderTag.values));
    for (final MapEntry(:key, :value) in stored.entries) {
      final model = RiderReviewModel.fromMap({
        'stars': 5,
        'tags': [value],
        'ratedAt': 0,
      });
      expect(model.tags, {key});
    }
  });

  final malformed = <String, Map<String, Object?>>{
    'missing stars': {'tags': <Object?>[], 'ratedAt': 0},
    'unknown tag': {
      'stars': 5,
      'tags': ['rude'],
      'ratedAt': 0,
    },
    'stars 0': {'stars': 0, 'tags': <Object?>[], 'ratedAt': 0},
    'stars 6': {'stars': 6, 'tags': <Object?>[], 'ratedAt': 0},
    'ratedAt not an int': {'stars': 5, 'tags': <Object?>[], 'ratedAt': 'x'},
  };
  for (final MapEntry(:key, :value) in malformed.entries) {
    test('malformed ($key) throws ServerException', () {
      expect(
        () => RiderReviewModel.fromMap(value),
        throwsA(isA<ServerException>()),
      );
    });
  }
}
