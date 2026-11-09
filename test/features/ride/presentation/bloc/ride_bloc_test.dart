import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';

import '../../ride_fixtures.dart';

class _MockWatchRide extends Mock implements WatchRide {}

void main() {
  late _MockWatchRide watchRide;
  const subscribe = RideSubscriptionRequested(sampleRideId);

  setUp(() => watchRide = _MockWatchRide());

  void stub(List<Result<Ride?>> results) => when(
    () => watchRide(sampleRideId),
  ).thenAnswer((_) => Stream.fromIterable(results));

  blocTest<RideBloc, RideState>(
    'a ride gives success',
    setUp: () => stub([Ok(sampleRide)]),
    build: () => RideBloc(watchRide),
    act: (bloc) => bloc.add(subscribe),
    expect: () => [
      const RideState(status: RideViewStatus.loading),
      RideState(status: RideViewStatus.success, ride: sampleRide),
    ],
  );

  blocTest<RideBloc, RideState>(
    'no such ride gives empty',
    setUp: () => stub([const Ok(null)]),
    build: () => RideBloc(watchRide),
    act: (bloc) => bloc.add(subscribe),
    expect: () => const [
      RideState(status: RideViewStatus.loading),
      RideState(status: RideViewStatus.empty),
    ],
  );

  blocTest<RideBloc, RideState>(
    'a ride that disappears drops it',
    setUp: () => stub([Ok(sampleRide), const Ok(null)]),
    build: () => RideBloc(watchRide),
    act: (bloc) => bloc.add(subscribe),
    skip: 2,
    expect: () => const [RideState(status: RideViewStatus.empty)],
  );

  blocTest<RideBloc, RideState>(
    'a failure keeps the last ride and the failure',
    setUp: () => stub([Ok(sampleRide), const Err(ServerFailure())]),
    build: () => RideBloc(watchRide),
    act: (bloc) => bloc.add(subscribe),
    skip: 2,
    expect: () => [
      RideState(
        status: RideViewStatus.failure,
        ride: sampleRide,
        failure: const ServerFailure(),
      ),
    ],
  );

  blocTest<RideBloc, RideState>(
    'retrying subscribes again',
    setUp: () => stub([Ok(sampleRide)]),
    build: () => RideBloc(watchRide),
    seed: () => const RideState(
      status: RideViewStatus.failure,
      failure: ServerFailure(),
    ),
    act: (bloc) => bloc.add(subscribe),
    expect: () => [
      const RideState(status: RideViewStatus.loading),
      RideState(status: RideViewStatus.success, ride: sampleRide),
    ],
  );
}
