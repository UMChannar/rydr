import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/domain/usecases/watch_nearby_drivers.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';

class _MockWatch extends Mock implements WatchNearbyDrivers {}

void main() {
  const a = Coordinates(33.69, 73.06);
  const b = Coordinates(33.8, 73.2);
  const driver = NearbyDriver(
    id: 'd1',
    position: Coordinates(33.7, 73.07),
    bearing: 0,
    rideType: RideType.bike,
  );
  const failure = ServerFailure();
  late _MockWatch watch;

  setUpAll(() => registerFallbackValue(a));
  setUp(() => watch = _MockWatch());

  blocTest<NearbyDriversBloc, NearbyDriversState>(
    'drivers give success',
    setUp: () => when(
      () => watch(a),
    ).thenAnswer((_) => Stream.value(const Ok([driver]))),
    build: () => NearbyDriversBloc(watch),
    act: (bloc) => bloc.add(const NearbyDriversSubscriptionRequested(a)),
    expect: () => const [
      NearbyDriversState(status: NearbyDriversStatus.loading, center: a),
      NearbyDriversState(
        status: NearbyDriversStatus.success,
        drivers: [driver],
        center: a,
      ),
    ],
  );

  blocTest<NearbyDriversBloc, NearbyDriversState>(
    'no drivers give empty',
    setUp: () => when(
      () => watch(a),
    ).thenAnswer((_) => Stream.value(const Ok(<NearbyDriver>[]))),
    build: () => NearbyDriversBloc(watch),
    act: (bloc) => bloc.add(const NearbyDriversSubscriptionRequested(a)),
    expect: () => const [
      NearbyDriversState(status: NearbyDriversStatus.loading, center: a),
      NearbyDriversState(status: NearbyDriversStatus.empty, center: a),
    ],
  );

  blocTest<NearbyDriversBloc, NearbyDriversState>(
    'an error gives failure',
    setUp: () => when(
      () => watch(a),
    ).thenAnswer((_) => Stream.value(const Err(failure))),
    build: () => NearbyDriversBloc(watch),
    act: (bloc) => bloc.add(const NearbyDriversSubscriptionRequested(a)),
    expect: () => const [
      NearbyDriversState(status: NearbyDriversStatus.loading, center: a),
      NearbyDriversState(
        status: NearbyDriversStatus.failure,
        failure: failure,
        center: a,
      ),
    ],
  );

  test(
    'a new subscription cancels the old stream and keeps old drivers',
    () async {
      var firstCancelled = false;
      final first = StreamController<Result<List<NearbyDriver>>>(
        onCancel: () => firstCancelled = true,
      );
      when(() => watch(a)).thenAnswer((_) => first.stream);
      when(() => watch(b)).thenAnswer((_) => const Stream.empty());
      final bloc = NearbyDriversBloc(watch)
        ..add(const NearbyDriversSubscriptionRequested(a));
      await Future<void>.delayed(Duration.zero);
      first.add(const Ok([driver]));
      await Future<void>.delayed(Duration.zero);

      bloc.add(const NearbyDriversSubscriptionRequested(b));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(firstCancelled, isTrue);
      expect(bloc.state.center, b);
      expect(bloc.state.status, NearbyDriversStatus.loading);
      expect(bloc.state.drivers, [driver]);
      await bloc.close();
      await first.close();
    },
  );
}
