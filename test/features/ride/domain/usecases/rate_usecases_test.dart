import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/driver_tag.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';
import 'package:rydr/features/ride/domain/repositories/ride_repository.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver.dart';
import 'package:rydr/features/ride/domain/usecases/rate_driver_params.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider.dart';
import 'package:rydr/features/ride/domain/usecases/rate_rider_params.dart';

import '../../ride_fixtures.dart';

class _MockRepository extends Mock implements RideRepository {}

void main() {
  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  const driverParams = RateDriverParams(
    rideId: sampleRideId,
    riderId: sampleRiderId,
    stars: 5,
    tags: {DriverTag.polite},
    comment: 'Thanks',
    tip: 5000,
  );
  const riderParams = RateRiderParams(
    rideId: sampleRideId,
    driverId: 'driver-1',
    stars: 4,
    tags: {RiderTag.onTime},
  );

  for (final failure in [false, true]) {
    test('RateDriver forwards to the repository (failure: $failure)', () async {
      final Result<Ride> expected = failure
          ? const Err(ValidationFailure('no'))
          : Ok(sampleRide);
      when(
        () => repository.rateDriver(driverParams),
      ).thenAnswer((_) async => expected);

      expect(await RateDriver(repository)(driverParams), same(expected));

      verify(() => repository.rateDriver(driverParams)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('RateRider forwards to the repository (failure: $failure)', () async {
      final Result<void> expected = failure
          ? const Err(ValidationFailure('no'))
          : const Ok(null);
      when(
        () => repository.rateRider(riderParams),
      ).thenAnswer((_) async => expected);

      expect(await RateRider(repository)(riderParams), same(expected));

      verify(() => repository.rateRider(riderParams)).called(1);
      verifyNoMoreInteractions(repository);
    });
  }

  test('params hide the ride id, the comment and the driver', () {
    expect(driverParams.toString(), isNot(contains('Thanks')));
    expect(driverParams.toString(), isNot(contains(sampleRideId)));
    expect(riderParams.toString(), isNot(contains('driver-1')));
  });
}
