import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/domain/services/ride_timeouts.dart';
import 'package:rydr/features/ride/domain/services/trip_clock.dart';

void main() {
  final arrivedAt = DateTime.utc(2026, 11, 14, 10);

  test('free waiting is three minutes', () {
    expect(RideTimeouts.freeWaiting, const Duration(minutes: 3));
  });

  group('freeWaitingLeft', () {
    const cases = [
      (Duration.zero, Duration(minutes: 3)),
      (Duration(seconds: 45), Duration(minutes: 2, seconds: 15)),
      (Duration(minutes: 3), Duration.zero),
      (Duration(minutes: 10), Duration.zero),
      (Duration(seconds: -30), Duration(minutes: 3)),
    ];
    for (final (since, left) in cases) {
      test('$since after arriving leaves $left', () {
        expect(
          TripClock.freeWaitingLeft(
            arrivedAt: arrivedAt,
            now: arrivedAt.add(since),
          ),
          left,
        );
      });
    }
  });

  group('elapsed', () {
    test('is the time since the start', () {
      expect(
        TripClock.elapsed(
          since: arrivedAt,
          now: arrivedAt.add(const Duration(minutes: 7)),
        ),
        const Duration(minutes: 7),
      );
    });

    test('is never negative', () {
      expect(
        TripClock.elapsed(
          since: arrivedAt,
          now: arrivedAt.subtract(const Duration(seconds: 5)),
        ),
        Duration.zero,
      );
    });
  });
}
