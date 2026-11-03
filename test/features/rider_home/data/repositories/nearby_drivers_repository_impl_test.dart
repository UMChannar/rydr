import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/data/datasources/nearby_drivers_remote_data_source.dart';
import 'package:rydr/features/rider_home/data/models/nearby_driver_model.dart';
import 'package:rydr/features/rider_home/data/repositories/nearby_drivers_repository_impl.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';

class _MockRemote extends Mock implements NearbyDriversRemoteDataSource {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  const center = Coordinates(33.69, 73.06);
  late _MockRemote remote;
  late NearbyDriversRepositoryImpl repository;

  setUp(() {
    remote = _MockRemote();
    final logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
    repository = NearbyDriversRepositoryImpl(remote: remote, logger: logger);
  });

  test('maps models to entities', () async {
    when(() => remote.watchNearbyDrivers(center)).thenAnswer(
      (_) => Stream.value(const [
        NearbyDriverModel(
          id: 'd1',
          latitude: 33.7,
          longitude: 73.07,
          heading: 90,
          rideType: RideType.comfort,
        ),
      ]),
    );

    final results = await repository.watchNearbyDrivers(center).toList();

    expect((results.single as Ok<List<NearbyDriver>>).value, const [
      NearbyDriver(
        id: 'd1',
        position: Coordinates(33.7, 73.07),
        bearing: 90,
        rideType: RideType.comfort,
      ),
    ]);
  });

  test('a ServerException becomes Err(ServerFailure)', () async {
    when(
      () => remote.watchNearbyDrivers(center),
    ).thenAnswer((_) => Stream.error(const ServerException()));

    final results = await repository.watchNearbyDrivers(center).toList();

    expect(
      (results.single as Err<List<NearbyDriver>>).failure,
      isA<ServerFailure>(),
    );
  });
}
