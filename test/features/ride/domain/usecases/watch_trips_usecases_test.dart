import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/repositories/ride_history_repository.dart';
import 'package:rydr/features/ride/domain/usecases/watch_driver_trips.dart';
import 'package:rydr/features/ride/domain/usecases/watch_rider_trips.dart';
import 'package:rydr/features/ride/domain/usecases/watch_trip.dart';

import '../../ride_fixtures.dart';

class _MockRepository extends Mock implements RideHistoryRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  test('WatchRiderTrips forwards the rider id and its stream', () async {
    final results = <Result<List<Ride>>>[
      Ok([sampleRide]),
      const Err(CacheFailure()),
    ];
    when(
      () => repository.watchRiderTrips('rider-1'),
    ).thenAnswer((_) => Stream.fromIterable(results));

    expect(await WatchRiderTrips(repository)('rider-1').toList(), results);
    verify(() => repository.watchRiderTrips('rider-1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('WatchDriverTrips forwards the driver id and its stream', () async {
    final results = <Result<List<Ride>>>[
      Ok([sampleRide]),
    ];
    when(
      () => repository.watchDriverTrips('driver-1'),
    ).thenAnswer((_) => Stream.fromIterable(results));

    expect(await WatchDriverTrips(repository)('driver-1').toList(), results);
    verify(() => repository.watchDriverTrips('driver-1')).called(1);
    verifyNoMoreInteractions(repository);
  });

  test('WatchTrip forwards the ride id, null included', () async {
    final results = <Result<Ride?>>[Ok(sampleRide), const Ok(null)];
    when(
      () => repository.watchTrip(sampleRideId),
    ).thenAnswer((_) => Stream.fromIterable(results));

    expect(await WatchTrip(repository)(sampleRideId).toList(), results);
    verify(() => repository.watchTrip(sampleRideId)).called(1);
    verifyNoMoreInteractions(repository);
  });
}
