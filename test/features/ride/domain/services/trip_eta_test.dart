import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/ride/domain/services/trip_eta.dart';

void main() {
  const start = Coordinates(33.7, 73.05);
  final end = GeoMath.offset(start, 1000, 90);
  final route = TripRoute(
    distanceMeters: 1000,
    durationSeconds: 600,
    points: [start, end],
  );

  group('along', () {
    test('at the start nothing is covered', () {
      final progress = TripEta.along(route, start);
      expect(progress.fraction, closeTo(0, 0.001));
      expect(progress.remainingMeters, closeTo(1000, 2));
      expect(progress.remaining.inSeconds, closeTo(600, 1));
    });

    test('halfway splits the length and the time', () {
      final progress = TripEta.along(route, GeoMath.offset(start, 500, 90));
      expect(progress.fraction, closeTo(0.5, 0.01));
      expect(progress.remainingMeters, closeTo(500, 3));
      expect(progress.remaining.inSeconds, closeTo(300, 3));
    });

    test('at the end nothing is left', () {
      final progress = TripEta.along(route, end);
      expect(progress.fraction, closeTo(1, 0.001));
      expect(progress.remainingMeters, closeTo(0, 2));
      expect(progress.remaining.inSeconds, 0);
    });

    test('beyond either end is clamped', () {
      expect(
        TripEta.along(route, GeoMath.offset(start, 400, 270)).fraction,
        0,
      );
      expect(TripEta.along(route, GeoMath.offset(end, 400, 90)).fraction, 1);
    });

    test('the fraction follows the length, not the straight line', () {
      final corner = GeoMath.offset(start, 1000, 90);
      final far = GeoMath.offset(corner, 1000, 0);
      final bent = TripRoute(
        distanceMeters: 2000,
        durationSeconds: 120,
        points: [start, corner, far],
      );
      final progress = TripEta.along(bent, corner);
      expect(progress.fraction, closeTo(0.5, 0.01));
      expect(progress.remaining.inSeconds, closeTo(60, 2));
    });

    for (final points in [
      const <Coordinates>[],
      const [start],
      const [start, start],
    ]) {
      test('a route of ${points.length} points is finished', () {
        final progress = TripEta.along(
          TripRoute(
            distanceMeters: 0,
            durationSeconds: 60,
            points: points,
          ),
          start,
        );
        expect(progress.fraction, 1);
        expect(progress.remainingMeters, 0);
        expect(progress.remaining, Duration.zero);
      });
    }
  });

  group('displayMinutes', () {
    const cases = [
      (Duration.zero, 1),
      (Duration(seconds: 1), 1),
      (Duration(seconds: 60), 1),
      (Duration(seconds: 61), 2),
      (Duration(minutes: 4), 4),
      (Duration(minutes: 3, seconds: 20), 4),
    ];
    for (final (duration, minutes) in cases) {
      test('$duration shows $minutes', () {
        expect(TripEta.displayMinutes(duration), minutes);
      });
    }
  });
}
