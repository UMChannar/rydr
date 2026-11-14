import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/domain/usecases/go_offline.dart';
import 'package:rydr/features/driver/domain/usecases/go_online.dart';
import 'package:rydr/features/driver/domain/usecases/publish_driver_location.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

class _MockRepository extends Mock implements DriverAvailabilityRepository {}

void main() {
  const location = DriverLocation(
    driverId: 'driver-1',
    rideType: RideType.economy,
    position: Coordinates(33.7, 73.05),
    bearing: 90,
  );
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(location));
  setUp(() => repository = _MockRepository());

  test('GoOnline forwards the location', () async {
    when(() => repository.goOnline(any()))
        .thenAnswer((_) async => const Ok(null));
    final result = await GoOnline(repository)(location);
    expect(result, isA<Ok<void>>());
    verify(() => repository.goOnline(location)).called(1);
  });

  test('PublishDriverLocation forwards the location', () async {
    when(
      () => repository.publishLocation(any()),
    ).thenAnswer((_) async => const Ok(null));
    final result = await PublishDriverLocation(repository)(location);
    expect(result, isA<Ok<void>>());
    verify(() => repository.publishLocation(location)).called(1);
  });

  test('GoOffline forwards the driver id', () async {
    when(() => repository.goOffline(any()))
        .thenAnswer((_) async => const Ok(null));
    final result = await GoOffline(repository)('driver-1');
    expect(result, isA<Ok<void>>());
    verify(() => repository.goOffline('driver-1')).called(1);
  });

  test('DriverLocation hides its values in toString', () {
    expect(location.toString(), isNot(contains('driver-1')));
    expect(location.toString(), isNot(contains('33.7')));
  });
}
