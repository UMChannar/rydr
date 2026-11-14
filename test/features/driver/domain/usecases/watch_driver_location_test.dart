import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';

import '../../driver_fixtures.dart';

class _MockRepository extends Mock implements DriverAvailabilityRepository {}

void main() {
  test('forwards the driver id and the repository results', () async {
    final repository = _MockRepository();
    when(() => repository.watchLocation(sampleDriverId)).thenAnswer(
      (_) => Stream.fromIterable([
        const Ok<DriverLocation?>(sampleDriverLocation),
        const Err<DriverLocation?>(ServerFailure()),
      ]),
    );
    final results = await WatchDriverLocation(repository)(
      sampleDriverId,
    ).toList();
    expect((results[0] as Ok<DriverLocation?>).value, sampleDriverLocation);
    expect(results[1], isA<Err<DriverLocation?>>());
    verify(() => repository.watchLocation(sampleDriverId)).called(1);
  });
}
