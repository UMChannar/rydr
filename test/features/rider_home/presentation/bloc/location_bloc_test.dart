import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/usecase/usecase.dart';
import 'package:rydr/features/rider_home/domain/entities/location_availability.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/rider_home/domain/usecases/check_location_availability.dart';
import 'package:rydr/features/rider_home/domain/usecases/open_location_settings.dart';
import 'package:rydr/features/rider_home/domain/usecases/request_location_permission.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_current_position.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';

class _MockCheck extends Mock implements CheckLocationAvailability {}

class _MockRequest extends Mock implements RequestLocationPermission {}

class _MockWatch extends Mock implements WatchCurrentPosition {}

class _MockOpen extends Mock implements OpenLocationSettings {}

Future<void> _tick() => Future<void>.delayed(Duration.zero);

void main() {
  const point = Coordinates(33.7, 73.1);
  const point2 = Coordinates(33.71, 73.11);
  const failure = UnexpectedFailure();

  late _MockCheck check;
  late _MockRequest request;
  late _MockWatch watch;
  late _MockOpen open;
  late StreamController<Result<Coordinates>> streamController;

  setUpAll(() => registerFallbackValue(LocationSettingsTarget.app));

  setUp(() {
    check = _MockCheck();
    request = _MockRequest();
    watch = _MockWatch();
    open = _MockOpen();
    when(() => watch(const NoParams())).thenAnswer((_) => const Stream.empty());
  });

  LocationBloc build() => LocationBloc(check, request, watch, open);

  void checkReturns(LocationAvailability value) => when(
    () => check(const NoParams()),
  ).thenAnswer((_) async => Ok(value));

  group('LocationCheckRequested', () {
    blocTest<LocationBloc, LocationState>(
      'granted follows the position stream',
      setUp: () {
        checkReturns(LocationAvailability.granted);
        when(() => watch(const NoParams())).thenAnswer(
          (_) => Stream.fromIterable(const [Ok(point), Ok(point2)]),
        );
      },
      build: build,
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.checking),
        LocationState(status: LocationStatus.granted),
        LocationState(status: LocationStatus.granted, position: point),
        LocationState(status: LocationStatus.granted, position: point2),
      ],
    );

    for (final (availability, status) in [
      (LocationAvailability.denied, LocationStatus.denied),
      (LocationAvailability.deniedForever, LocationStatus.deniedForever),
      (LocationAvailability.serviceDisabled, LocationStatus.serviceDisabled),
    ]) {
      blocTest<LocationBloc, LocationState>(
        '$availability maps to $status without watching',
        setUp: () => checkReturns(availability),
        build: build,
        act: (bloc) => bloc.add(const LocationCheckRequested()),
        expect: () => [
          const LocationState(status: LocationStatus.checking),
          LocationState(status: status),
        ],
        verify: (_) => verifyNever(() => watch(const NoParams())),
      );
    }

    blocTest<LocationBloc, LocationState>(
      'a failed check shows the failure',
      setUp: () => when(
        () => check(const NoParams()),
      ).thenAnswer((_) async => const Err(failure)),
      build: build,
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.checking),
        LocationState(status: LocationStatus.failure, failure: failure),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'a stream error shows the failure',
      setUp: () {
        checkReturns(LocationAvailability.granted);
        when(
          () => watch(const NoParams()),
        ).thenAnswer((_) => Stream.value(const Err(failure)));
      },
      build: build,
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.checking),
        LocationState(status: LocationStatus.granted),
        LocationState(status: LocationStatus.failure, failure: failure),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'denied keeps deniedForever (Android re-check after a request)',
      setUp: () => checkReturns(LocationAvailability.denied),
      build: build,
      seed: () => const LocationState(status: LocationStatus.deniedForever),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const <LocationState>[],
    );

    blocTest<LocationBloc, LocationState>(
      'granted replaces deniedForever after the rider changes settings',
      setUp: () => checkReturns(LocationAvailability.granted),
      build: build,
      seed: () => const LocationState(status: LocationStatus.deniedForever),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [LocationState(status: LocationStatus.granted)],
    );

    blocTest<LocationBloc, LocationState>(
      'losing permission cancels the position stream and clears the fix',
      setUp: () {
        final controller = StreamController<Result<Coordinates>>();
        addTearDown(controller.close);
        streamController = controller;
        checkReturns(LocationAvailability.granted);
        when(() => watch(const NoParams()))
            .thenAnswer((_) => controller.stream);
      },
      build: build,
      act: (bloc) async {
        bloc.add(const LocationCheckRequested());
        await _tick();
        streamController.add(const Ok(point));
        await _tick();
        expect(streamController.hasListener, isTrue);
        checkReturns(LocationAvailability.denied);
        bloc.add(const LocationCheckRequested());
        await _tick();
      },
      expect: () => const [
        LocationState(status: LocationStatus.checking),
        LocationState(status: LocationStatus.granted),
        LocationState(status: LocationStatus.granted, position: point),
        LocationState(status: LocationStatus.denied),
      ],
      verify: (_) => expect(streamController.hasListener, isFalse),
    );

    blocTest<LocationBloc, LocationState>(
      'a resume while granted does not show checking and keeps the fix',
      setUp: () => checkReturns(LocationAvailability.granted),
      build: build,
      seed: () => const LocationState(
        status: LocationStatus.granted,
        position: point,
      ),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const <LocationState>[],
    );

    blocTest<LocationBloc, LocationState>(
      'revoked permission clears the position',
      setUp: () => checkReturns(LocationAvailability.denied),
      build: build,
      seed: () => const LocationState(
        status: LocationStatus.granted,
        position: point,
      ),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [LocationState(status: LocationStatus.denied)],
    );

    blocTest<LocationBloc, LocationState>(
      'is ignored while the permission dialog is open',
      build: build,
      seed: () => const LocationState(
        status: LocationStatus.denied,
        isRequesting: true,
      ),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const <LocationState>[],
      verify: (_) => verifyNever(() => check(const NoParams())),
    );

    blocTest<LocationBloc, LocationState>(
      'retry after a failure shows checking again',
      setUp: () => checkReturns(LocationAvailability.denied),
      build: build,
      seed: () => const LocationState(
        status: LocationStatus.failure,
        failure: failure,
      ),
      act: (bloc) => bloc.add(const LocationCheckRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.checking),
        LocationState(status: LocationStatus.denied),
      ],
    );
  });

  group('LocationPermissionRequested', () {
    blocTest<LocationBloc, LocationState>(
      'granted ends the request and starts a check',
      setUp: () {
        when(
          () => request(const NoParams()),
        ).thenAnswer((_) async => const Ok(LocationAvailability.granted));
        checkReturns(LocationAvailability.granted);
        when(
          () => watch(const NoParams()),
        ).thenAnswer((_) => Stream.value(const Ok(point)));
      },
      build: build,
      seed: () => const LocationState(status: LocationStatus.denied),
      act: (bloc) => bloc.add(const LocationPermissionRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.denied, isRequesting: true),
        LocationState(status: LocationStatus.denied),
        LocationState(status: LocationStatus.granted),
        LocationState(status: LocationStatus.granted, position: point),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'denied forever moves to the blocked status',
      setUp: () => when(
        () => request(const NoParams()),
      ).thenAnswer((_) async => const Ok(LocationAvailability.deniedForever)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.denied),
      act: (bloc) => bloc.add(const LocationPermissionRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.denied, isRequesting: true),
        LocationState(status: LocationStatus.deniedForever),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'an error shows the failure',
      setUp: () => when(
        () => request(const NoParams()),
      ).thenAnswer((_) async => const Err(failure)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.denied),
      act: (bloc) => bloc.add(const LocationPermissionRequested()),
      expect: () => const [
        LocationState(status: LocationStatus.denied, isRequesting: true),
        LocationState(status: LocationStatus.failure, failure: failure),
      ],
    );

    test('a second tap while requesting is dropped', () async {
      final gate = Completer<Result<LocationAvailability>>();
      when(() => request(const NoParams())).thenAnswer((_) => gate.future);
      final bloc = build()
        ..emit(const LocationState(status: LocationStatus.denied));
      bloc
        ..add(const LocationPermissionRequested())
        ..add(const LocationPermissionRequested());
      await _tick();
      gate.complete(const Ok(LocationAvailability.denied));
      await _tick();
      verify(() => request(const NoParams())).called(1);
      await bloc.close();
    });
  });

  group('LocationSettingsRequested', () {
    blocTest<LocationBloc, LocationState>(
      'an error sets settingsFailure and keeps the status',
      setUp: () => when(
        () => open(LocationSettingsTarget.app),
      ).thenAnswer((_) async => const Err(failure)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.deniedForever),
      act: (bloc) => bloc.add(
        const LocationSettingsRequested(LocationSettingsTarget.app),
      ),
      expect: () => const [
        LocationState(
          status: LocationStatus.deniedForever,
          settingsFailure: failure,
        ),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'two failures in a row each reach listeners',
      setUp: () => when(
        () => open(LocationSettingsTarget.app),
      ).thenAnswer((_) async => const Err(failure)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.deniedForever),
      act: (bloc) async {
        bloc.add(const LocationSettingsRequested(LocationSettingsTarget.app));
        await _tick();
        bloc.add(const LocationSettingsRequested(LocationSettingsTarget.app));
      },
      expect: () => const [
        LocationState(
          status: LocationStatus.deniedForever,
          settingsFailure: failure,
        ),
        LocationState(status: LocationStatus.deniedForever),
        LocationState(
          status: LocationStatus.deniedForever,
          settingsFailure: failure,
        ),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'Ok(false) sets settingsFailure',
      setUp: () => when(
        () => open(LocationSettingsTarget.device),
      ).thenAnswer((_) async => const Ok(false)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.serviceDisabled),
      act: (bloc) => bloc.add(
        const LocationSettingsRequested(LocationSettingsTarget.device),
      ),
      expect: () => const [
        LocationState(
          status: LocationStatus.serviceDisabled,
          settingsFailure: failure,
        ),
      ],
    );

    blocTest<LocationBloc, LocationState>(
      'success changes nothing',
      setUp: () => when(
        () => open(LocationSettingsTarget.app),
      ).thenAnswer((_) async => const Ok(true)),
      build: build,
      seed: () => const LocationState(status: LocationStatus.deniedForever),
      act: (bloc) => bloc.add(
        const LocationSettingsRequested(LocationSettingsTarget.app),
      ),
      expect: () => const <LocationState>[],
    );
  });

  group('prompt dismissal', () {
    blocTest<LocationBloc, LocationState>(
      'dismiss and reopen toggle promptDismissed',
      build: build,
      seed: () => const LocationState(status: LocationStatus.denied),
      act: (bloc) => bloc
        ..add(const LocationPromptDismissed())
        ..add(const LocationPromptReopened()),
      expect: () => const [
        LocationState(status: LocationStatus.denied, promptDismissed: true),
        LocationState(status: LocationStatus.denied),
      ],
    );
  });

  test('the anchor falls back to the default city', () {
    expect(const LocationState().anchor, AppConstants.defaultMapCenter);
  });
}
