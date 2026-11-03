import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/location_access.dart';
import 'package:rydr/core/services/location_service.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';

class _MockService extends Mock implements LocationService {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late _MockService service;
  late _MockLogger logger;

  setUp(() {
    service = _MockService();
    logger = _MockLogger();
    when(
      () => logger.error(
        any(),
        error: any(named: 'error'),
        stackTrace: any(named: 'stackTrace'),
      ),
    ).thenReturn(null);
  });

  group('CheckLocationAvailability', () {
    test('combines the device switch and the permission', () async {
      final table = <(bool, LocationAccess, LocationAvailability)>[
        (true, LocationAccess.granted, LocationAvailability.granted),
        (true, LocationAccess.denied, LocationAvailability.denied),
        (
          true,
          LocationAccess.deniedForever,
          LocationAvailability.deniedForever,
        ),
        (false, LocationAccess.granted, LocationAvailability.serviceDisabled),
        (false, LocationAccess.denied, LocationAvailability.serviceDisabled),
      ];
      for (final (enabled, access, expected) in table) {
        when(() => service.isServiceEnabled()).thenAnswer((_) async => enabled);
        when(() => service.checkPermission()).thenAnswer((_) async => access);
        final result = await CheckLocationAvailability(service, logger)(
          const NoParams(),
        );
        expect((result as Ok<LocationAvailability>).value, expected);
      }
    });

    test('maps a plugin error to a failure', () async {
      when(() => service.isServiceEnabled()).thenThrow(StateError('boom'));
      final result = await CheckLocationAvailability(service, logger)(
        const NoParams(),
      );
      expect(result, isA<Err<LocationAvailability>>());
    });
  });

  group('RequestLocationPermission', () {
    test('does not ask when the device switch is off', () async {
      when(() => service.isServiceEnabled()).thenAnswer((_) async => false);
      final result = await RequestLocationPermission(service, logger)(
        const NoParams(),
      );
      expect(
        (result as Ok<LocationAvailability>).value,
        LocationAvailability.serviceDisabled,
      );
      verifyNever(() => service.requestPermission());
    });

    test('returns the answer of the system dialog', () async {
      when(() => service.isServiceEnabled()).thenAnswer((_) async => true);
      when(
        () => service.requestPermission(),
      ).thenAnswer((_) async => LocationAccess.deniedForever);
      final result = await RequestLocationPermission(service, logger)(
        const NoParams(),
      );
      expect(
        (result as Ok<LocationAvailability>).value,
        LocationAvailability.deniedForever,
      );
    });
  });

  group('WatchCurrentPosition', () {
    test('wraps positions in Ok and errors in Err', () async {
      const point = Coordinates(1, 2);
      when(() => service.watchPosition()).thenAnswer(
        (_) async* {
          yield point;
          throw const NetworkException();
        },
      );
      final results = await WatchCurrentPosition(
        service,
        logger,
      )(const NoParams()).toList();
      expect((results[0] as Ok<Coordinates>).value, point);
      expect((results[1] as Err<Coordinates>).failure, isA<NetworkFailure>());
    });

    test('a synchronous throw becomes an Err', () async {
      when(() => service.watchPosition()).thenThrow(StateError('x'));
      final results = await WatchCurrentPosition(
        service,
        logger,
      )(const NoParams()).toList();
      expect(results.single, isA<Err<Coordinates>>());
    });
  });

  group('OpenLocationSettings', () {
    test('opens the matching settings screen', () async {
      when(() => service.openAppSettings()).thenAnswer((_) async => true);
      when(() => service.openLocationSettings()).thenAnswer((_) async => false);
      final useCase = OpenLocationSettings(service, logger);
      expect(
        (await useCase(LocationSettingsTarget.app) as Ok<bool>).value,
        isTrue,
      );
      expect(
        (await useCase(LocationSettingsTarget.device) as Ok<bool>).value,
        isFalse,
      );
      verify(() => service.openAppSettings()).called(1);
      verify(() => service.openLocationSettings()).called(1);
    });

    test('a thrown error becomes an Err', () async {
      when(() => service.openAppSettings()).thenThrow(StateError('x'));
      expect(
        await OpenLocationSettings(service, logger)(LocationSettingsTarget.app),
        isA<Err<bool>>(),
      );
    });
  });
}
