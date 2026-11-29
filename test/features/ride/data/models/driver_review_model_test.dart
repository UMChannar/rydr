import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/ride/data/models/driver_review_model.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';

void main() {
  final review = DriverReview(
    stars: 4,
    tags: const {DriverTag.cleanCar, DriverTag.safeDriving},
    comment: 'Smooth ride',
    ratedAt: DateTime.utc(2026, 11, 8, 15),
  );

  test('round trips through the map and the entity', () {
    final model = DriverReviewModel.fromEntity(review);
    final restored = DriverReviewModel.fromMap(model.toMap());
    expect(restored, model);
    expect(restored.toEntity(), review);
  });

  test('stores snake_case tags and UTC milliseconds', () {
    final map = DriverReviewModel.fromEntity(review).toMap();
    expect(map['tags'], ['clean_car', 'safe_driving']);
    expect(map['stars'], 4);
    expect(map['comment'], 'Smooth ride');
    expect(
      map['ratedAt'],
      DateTime.utc(2026, 11, 8, 15).millisecondsSinceEpoch,
    );
  });

  test('every tag has a stored name that reads back', () {
    const stored = {
      DriverTag.cleanCar: 'clean_car',
      DriverTag.polite: 'polite',
      DriverTag.safeDriving: 'safe_driving',
    };
    expect(stored.keys, unorderedEquals(DriverTag.values));
    for (final MapEntry(:key, :value) in stored.entries) {
      final model = DriverReviewModel.fromMap({
        'stars': 5,
        'tags': [value],
        'comment': '',
        'ratedAt': 0,
      });
      expect(model.tags, {key});
    }
  });

  final malformed = <String, Map<String, Object?>>{
    'missing stars': {'tags': <Object?>[], 'comment': '', 'ratedAt': 0},
    'stars not an int': {
      'stars': '5',
      'tags': <Object?>[],
      'comment': '',
      'ratedAt': 0,
    },
    'unknown tag': {
      'stars': 5,
      'tags': ['loud'],
      'comment': '',
      'ratedAt': 0,
    },
    'tags not a list': {'stars': 5, 'tags': 'x', 'comment': '', 'ratedAt': 0},
    'stars 0': {'stars': 0, 'tags': <Object?>[], 'comment': '', 'ratedAt': 0},
    'stars 6': {'stars': 6, 'tags': <Object?>[], 'comment': '', 'ratedAt': 0},
    'missing ratedAt': {'stars': 5, 'tags': <Object?>[], 'comment': ''},
  };
  for (final MapEntry(:key, :value) in malformed.entries) {
    test('malformed ($key) throws ServerException without the content', () {
      expect(
        () => DriverReviewModel.fromMap(value),
        throwsA(
          isA<ServerException>().having(
            (e) => e.message,
            'message',
            isNot(contains('loud')),
          ),
        ),
      );
    });
  }

  test('toString hides the comment', () {
    expect(review.toString(), isNot(contains('Smooth')));
    expect(
      DriverReviewModel.fromEntity(review).toString(),
      isNot(contains('Smooth')),
    );
  });
}
