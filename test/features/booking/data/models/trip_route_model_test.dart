import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/data/models/trip_route_model.dart';

void main() {
  // Two points at precision 6: (38.5, -120.2) and (40.7, -120.95).
  const geometry = '_izlhA~rlgdF_{geC~ywl@';

  test('parses an OSRM route and rounds metres and seconds', () {
    final model = TripRouteModel.fromOsrmJson({
      'distance': 6400.6,
      'duration': 1079.4,
      'geometry': geometry,
    });

    expect(model.distanceMeters, 6401);
    expect(model.durationSeconds, 1079);
    expect(model.points, hasLength(2));
    expect(model.points.first.latitude, closeTo(38.5, 1e-9));
    expect(model.points.first.longitude, closeTo(-120.2, 1e-9));
    expect(model.points.last.latitude, closeTo(40.7, 1e-9));
  });

  test('toEntity keeps the values', () {
    const model = TripRouteModel(
      distanceMeters: 10,
      durationSeconds: 2,
      points: [Coordinates(1, 2)],
    );

    final route = model.toEntity();

    expect(route.distanceMeters, 10);
    expect(route.durationSeconds, 2);
    expect(route.points, [const Coordinates(1, 2)]);
  });

  test('a broken geometry is a ServerException', () {
    expect(
      () => TripRouteModel.fromOsrmJson({
        'distance': 1,
        'duration': 1,
        'geometry': '_izlhA~rlg',
      }),
      throwsA(isA<ServerException>()),
    );
  });

  test('a missing or mistyped field is a ServerException', () {
    for (final json in <Map<String, Object?>>[
      {'duration': 1, 'geometry': geometry},
      {'distance': 1, 'geometry': geometry},
      {'distance': 1, 'duration': 1},
      {'distance': 'far', 'duration': 1, 'geometry': geometry},
      {'distance': 1, 'duration': 1, 'geometry': 5},
    ]) {
      expect(
        () => TripRouteModel.fromOsrmJson(json),
        throwsA(isA<ServerException>()),
      );
    }
  });
}
