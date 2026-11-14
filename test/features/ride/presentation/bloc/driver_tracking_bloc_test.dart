import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/services/pickup_eta_estimator.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/driver/domain/usecases/watch_driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/usecases/get_driver_profile.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';

import '../../../profile/profile_fixtures.dart';

class _MockGetDriverProfile extends Mock implements GetDriverProfile {}

class _MockWatchDriverLocation extends Mock implements WatchDriverLocation {}

void main() {
  const pickup = Coordinates(33.7, 73.05);
  const driverId = 'sim-driver-2';
  final nearby = DriverLocation(
    driverId: driverId,
    rideType: RideType.economy,
    position: GeoMath.offset(pickup, 1000, 90),
    bearing: 10,
  );
  final nearer = DriverLocation(
    driverId: driverId,
    rideType: RideType.economy,
    position: GeoMath.offset(pickup, 100, 90),
    bearing: 20,
  );
  const started = DriverTrackingStarted(
    driverId: driverId,
    pickup: pickup,
    rideType: RideType.economy,
  );
  final etaOf = const PickupEtaEstimator().etaFor;

  late _MockGetDriverProfile getProfile;
  late _MockWatchDriverLocation watchLocation;

  setUp(() {
    getProfile = _MockGetDriverProfile();
    watchLocation = _MockWatchDriverLocation();
    when(() => getProfile(driverId)).thenAnswer(
      (_) async => const Ok<DriverPublicProfile?>(sampleDriverPublicProfile),
    );
    when(
      () => watchLocation(driverId),
    ).thenAnswer((_) => const Stream<Result<DriverLocation?>>.empty());
  });

  DriverTrackingBloc build() => DriverTrackingBloc(
    getProfile,
    watchLocation,
    const PickupEtaEstimator(),
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'loads the profile and then follows the location',
    build: build,
    setUp: () => when(() => watchLocation(driverId)).thenAnswer(
      (_) => Stream.fromIterable([
        Ok<DriverLocation?>(nearby),
        Ok<DriverLocation?>(nearer),
      ]),
    ),
    act: (bloc) => bloc.add(started),
    expect: () => [
      const DriverTrackingState(),
      const DriverTrackingState(
        profileStatus: DriverProfileStatus.ready,
        profile: sampleDriverPublicProfile,
      ),
      DriverTrackingState(
        profileStatus: DriverProfileStatus.ready,
        profile: sampleDriverPublicProfile,
        location: nearby,
        pickupEta: etaOf(
          from: nearby.position,
          to: pickup,
          type: RideType.economy,
        ),
      ),
      DriverTrackingState(
        profileStatus: DriverProfileStatus.ready,
        profile: sampleDriverPublicProfile,
        location: nearer,
        pickupEta: const Duration(minutes: 1),
      ),
    ],
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'an unknown driver falls back to unavailable',
    build: build,
    setUp: () => when(
      () => getProfile(driverId),
    ).thenAnswer((_) async => const Ok<DriverPublicProfile?>(null)),
    act: (bloc) => bloc.add(started),
    expect: () => [
      const DriverTrackingState(),
      const DriverTrackingState(profileStatus: DriverProfileStatus.unavailable),
    ],
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'a failed lookup falls back to unavailable and still tracks',
    build: build,
    setUp: () {
      when(
        () => getProfile(driverId),
      ).thenAnswer(
        (_) async => const Err<DriverPublicProfile?>(ServerFailure()),
      );
      when(() => watchLocation(driverId)).thenAnswer(
        (_) => Stream.value(Ok<DriverLocation?>(nearby)),
      );
    },
    act: (bloc) => bloc.add(started),
    verify: (bloc) {
      expect(bloc.state.profileStatus, DriverProfileStatus.unavailable);
      expect(bloc.state.profile, isNull);
      expect(bloc.state.location, nearby);
    },
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'a location error keeps the last location and records the failure',
    build: build,
    setUp: () => when(() => watchLocation(driverId)).thenAnswer(
      (_) => Stream.fromIterable([
        Ok<DriverLocation?>(nearby),
        const Err<DriverLocation?>(ServerFailure()),
      ]),
    ),
    act: (bloc) => bloc.add(started),
    verify: (bloc) {
      expect(bloc.state.location, nearby);
      expect(bloc.state.pickupEta, isNotNull);
      expect(bloc.state.locationFailure, isA<ServerFailure>());
    },
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'a null location clears the location, the estimate and the failure',
    build: build,
    setUp: () => when(() => watchLocation(driverId)).thenAnswer(
      (_) => Stream.fromIterable([
        Ok<DriverLocation?>(nearby),
        const Err<DriverLocation?>(ServerFailure()),
        const Ok<DriverLocation?>(null),
      ]),
    ),
    act: (bloc) => bloc.add(started),
    verify: (bloc) {
      expect(bloc.state.location, isNull);
      expect(bloc.state.pickupEta, isNull);
      expect(bloc.state.locationFailure, isNull);
    },
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'a recovered location clears the failure',
    build: build,
    setUp: () => when(() => watchLocation(driverId)).thenAnswer(
      (_) => Stream.fromIterable([
        const Err<DriverLocation?>(ServerFailure()),
        Ok<DriverLocation?>(nearby),
      ]),
    ),
    act: (bloc) => bloc.add(started),
    verify: (bloc) {
      expect(bloc.state.location, nearby);
      expect(bloc.state.locationFailure, isNull);
    },
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'loadProfile false skips the lookup and keeps the card',
    build: build,
    seed: () => const DriverTrackingState(
      profileStatus: DriverProfileStatus.ready,
      profile: sampleDriverPublicProfile,
    ),
    act: (bloc) => bloc.add(
      const DriverTrackingStarted(
        driverId: driverId,
        pickup: pickup,
        rideType: RideType.economy,
        loadProfile: false,
      ),
    ),
    verify: (bloc) {
      verifyNever(() => getProfile(any()));
      expect(bloc.state.profile, sampleDriverPublicProfile);
    },
  );

  blocTest<DriverTrackingBloc, DriverTrackingState>(
    'restarting drops the previous location subscription',
    build: build,
    setUp: () {
      final first = StreamController<Result<DriverLocation?>>();
      var calls = 0;
      when(() => watchLocation(driverId)).thenAnswer((_) {
        calls++;
        return calls == 1
            ? first.stream
            : Stream.value(Ok<DriverLocation?>(nearer));
      });
      addTearDown(first.close);
    },
    act: (bloc) async {
      bloc.add(started);
      await Future<void>.delayed(Duration.zero);
      bloc.add(started);
    },
    verify: (bloc) {
      verify(() => watchLocation(driverId)).called(2);
      expect(bloc.state.location, nearer);
    },
  );

  test('toString hides the profile and location', () {
    expect(
      DriverTrackingState(
        profile: sampleDriverPublicProfile,
        location: nearby,
      ).toString(),
      isNot(contains('Bilal')),
    );
  });

  test('the start event hides the driver and the pickup', () {
    expect(
      const DriverTrackingStarted(
        driverId: driverId,
        pickup: pickup,
        rideType: RideType.economy,
      ).toString(),
      'DriverTrackingStarted(redacted)',
    );
  });
}
