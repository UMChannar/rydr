import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/complete_trip.dart';
import 'package:rydr/features/ride/domain/usecases/head_to_pickup.dart';
import 'package:rydr/features/ride/domain/usecases/mark_driver_arrived.dart';
import 'package:rydr/features/ride/domain/usecases/start_trip.dart';

import '../../ride_fixtures.dart';

class _MockRepository extends Mock implements RideRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  final cases =
      <(String, UseCase<Ride, String> Function(RideRepository), RideStatus)>[
        ('HeadToPickup', HeadToPickup.new, RideStatus.driverArriving),
        ('MarkDriverArrived', MarkDriverArrived.new, RideStatus.driverArrived),
        ('StartTrip', StartTrip.new, RideStatus.inProgress),
        ('CompleteTrip', CompleteTrip.new, RideStatus.completed),
      ];

  for (final (name, create, status) in cases) {
    for (final failure in [false, true]) {
      test(
        '$name moves the ride to ${status.name} (failure: $failure)',
        () async {
          final Result<Ride> expected = failure
              ? const Err(NetworkFailure())
              : Ok(sampleRide);
          when(
            () => repository.changeStatus(sampleRideId, status),
          ).thenAnswer((_) async => expected);

          expect(await create(repository)(sampleRideId), same(expected));

          verify(() => repository.changeStatus(sampleRideId, status)).called(1);
          verifyNoMoreInteractions(repository);
        },
      );
    }
  }
}
