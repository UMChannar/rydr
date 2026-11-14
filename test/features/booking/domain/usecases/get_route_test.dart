import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/booking/domain/repositories/route_repository.dart';
import 'package:rydr/features/booking/domain/usecases/get_route.dart';
import 'package:rydr/features/booking/domain/usecases/route_params.dart';

class _MockRoutes extends Mock implements RouteRepository {}

void main() {
  const from = Coordinates(33.7, 73.05);
  const to = Coordinates(33.75, 73.1);
  const params = RouteParams(from: from, to: to);
  const route = TripRoute(
    distanceMeters: 6400,
    durationSeconds: 1080,
    points: [from, to],
  );
  late _MockRoutes routes;

  setUp(() => routes = _MockRoutes());

  test('returns the route between the two points', () async {
    when(
      () => routes.getRoute(from, to),
    ).thenAnswer((_) async => const Ok<TripRoute?>(route));

    final result = await GetRoute(routes)(params);

    expect((result as Ok<TripRoute?>).value, route);
  });

  test('passes on a missing route', () async {
    when(
      () => routes.getRoute(from, to),
    ).thenAnswer((_) async => const Ok<TripRoute?>(null));

    final result = await GetRoute(routes)(params);

    expect((result as Ok<TripRoute?>).value, isNull);
  });

  test('passes on a failure', () async {
    when(
      () => routes.getRoute(from, to),
    ).thenAnswer((_) async => const Err<TripRoute?>(NetworkFailure()));

    final result = await GetRoute(routes)(params);

    expect((result as Err<TripRoute?>).failure, isA<NetworkFailure>());
  });

  test('the params hide the points and compare by value', () {
    expect(params.toString(), 'RouteParams(redacted)');
    expect(params, const RouteParams(from: from, to: to));
  });
}
