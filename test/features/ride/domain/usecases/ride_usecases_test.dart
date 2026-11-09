import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/request_ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';

import '../../ride_fixtures.dart';

class _MockRepository extends Mock implements RideRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  group('RequestRide', () {
    test('returns the created ride', () async {
      when(
        () => repository.requestRide(sampleRequest),
      ).thenAnswer((_) async => Ok(sampleRide));

      final result = await RequestRide(repository)(sampleRequest);

      expect((result as Ok<Ride>).value, sampleRide);
    });

    test('passes a failure through', () async {
      when(
        () => repository.requestRide(sampleRequest),
      ).thenAnswer((_) async => const Err(NetworkFailure()));

      final result = await RequestRide(repository)(sampleRequest);

      expect((result as Err<Ride>).failure, const NetworkFailure());
    });
  });

  test('WatchRide follows the ride by id', () async {
    when(
      () => repository.watchRide(sampleRideId),
    ).thenAnswer((_) => Stream.value(Ok(sampleRide)));

    final result = await WatchRide(repository)(sampleRideId).first;

    expect((result as Ok<Ride?>).value, sampleRide);
  });
}
