import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/repositories/nearby_drivers_repository.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';

class _MockRepository extends Mock implements NearbyDriversRepository {}

void main() {
  test('passes the centre to the repository and forwards its stream', () async {
    const center = Coordinates(33.69, 73.06);
    const driver = NearbyDriver(
      id: 'd1',
      position: Coordinates(33.7, 73.07),
      bearing: 10,
      rideType: RideType.economy,
    );
    final repository = _MockRepository();
    when(
      () => repository.watchNearbyDrivers(center),
    ).thenAnswer((_) => Stream.value(const Ok([driver])));

    final results = await WatchNearbyDrivers(repository)(center).toList();

    expect((results.single as Ok<List<NearbyDriver>>).value, [driver]);
  });
}
