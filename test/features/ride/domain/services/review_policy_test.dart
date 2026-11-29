import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/ride/domain/entities/driver_review.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/review_policy.dart';

import '../../ride_fixtures.dart';

void main() {
  final completed = completedSampleRide();
  final rated = completedSampleRide(
    driverReview: DriverReview(
      stars: 5,
      ratedAt: DateTime.utc(2026, 11, 8, 15),
    ),
  );

  group('checkDriverReview', () {
    final cases = <(String, Ride, int, String, int, bool)>[
      ('valid', completed, 5, 'Great', 10000, true),
      ('valid with no tip and no comment', completed, 3, '', 0, true),
      ('stars 0', completed, 0, '', 0, false),
      ('stars 1', completed, 1, '', 0, true),
      ('stars 5', completed, 5, '', 0, true),
      ('stars 6', completed, 6, '', 0, false),
      ('comment of 200', completed, 5, 'a' * 200, 0, true),
      ('comment of 201', completed, 5, 'a' * 201, 0, false),
      (
        'comment of 200 plus padding',
        completed,
        5,
        '  ${'a' * 200}  ',
        0,
        true,
      ),
      ('tip not a preset', completed, 5, '', 7000, false),
      ('negative tip', completed, 5, '', -5000, false),
      ('tip 5000', completed, 5, '', 5000, true),
      ('tip 20000', completed, 5, '', 20000, true),
      ('already rated', rated, 5, '', 0, false),
      (
        'not completed',
        completedSampleRide(status: RideStatus.inProgress),
        5,
        '',
        0,
        false,
      ),
      (
        'cancelled',
        completedSampleRide(status: RideStatus.cancelledByRider),
        5,
        '',
        0,
        false,
      ),
    ];
    for (final (name, ride, stars, comment, tip, ok) in cases) {
      test(name, () {
        final result = ReviewPolicy.checkDriverReview(
          ride: ride,
          riderId: sampleRiderId,
          stars: stars,
          comment: comment,
          tip: tip,
        );
        if (ok) {
          expect(result, isNull);
        } else {
          expect(result, isA<ValidationFailure>());
        }
      });
    }

    test('a rider who does not own the ride is rejected', () {
      final result = ReviewPolicy.checkDriverReview(
        ride: completed,
        riderId: 'uid-2',
        stars: 5,
        comment: '',
        tip: 0,
      );
      expect(result, isA<ValidationFailure>());
    });

    final commentCases = <(String, String, bool)>[
      ('200 emoji pass', '👍' * 200, true),
      ('201 emoji fail', '👍' * 201, false),
      ('199 chars plus a skin-tone emoji pass', '${'a' * 199}👍🏽', true),
      ('200 chars plus a skin-tone emoji fail', '${'a' * 200}👍🏽', false),
    ];
    for (final (name, comment, ok) in commentCases) {
      test('comment length counts visible characters: $name', () {
        final result = ReviewPolicy.checkDriverReview(
          ride: completed,
          riderId: sampleRiderId,
          stars: 5,
          comment: comment,
          tip: 0,
        );
        expect(result == null, ok);
      });
    }

    test('an already rated ride is reported as rated', () {
      final result = ReviewPolicy.checkDriverReview(
        ride: rated,
        riderId: sampleRiderId,
        stars: 5,
        comment: '',
        tip: 0,
      );
      expect(result!.message, contains('already'));
    });
  });

  group('checkRiderReview', () {
    final cases = <(String, Ride, String, int, bool)>[
      ('valid', completed, 'driver-1', 5, true),
      ('stars 0', completed, 'driver-1', 0, false),
      ('stars 6', completed, 'driver-1', 6, false),
      ('wrong driver', completed, 'driver-2', 5, false),
      (
        'no driver on the ride',
        completedSampleRide(driverId: null),
        'driver-1',
        5,
        false,
      ),
      (
        'not completed',
        completedSampleRide(status: RideStatus.driverArrived),
        'driver-1',
        5,
        false,
      ),
    ];
    for (final (name, ride, driverId, stars, ok) in cases) {
      test(name, () {
        final result = ReviewPolicy.checkRiderReview(
          ride: ride,
          driverId: driverId,
          stars: stars,
        );
        if (ok) {
          expect(result, isNull);
        } else {
          expect(result, isA<ValidationFailure>());
        }
      });
    }
  });

  test('tip presets are none, Rs 50, Rs 100 and Rs 200', () {
    expect(ReviewPolicy.tipOptions, [0, 5000, 10000, 20000]);
  });
}
