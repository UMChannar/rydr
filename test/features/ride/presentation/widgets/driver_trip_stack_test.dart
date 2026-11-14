import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/driver_payout_calculator.dart';
import 'package:rydr/features/ride/domain/usecases/complete_trip.dart';
import 'package:rydr/features/ride/domain/usecases/head_to_pickup.dart';
import 'package:rydr/features/ride/domain/usecases/mark_driver_arrived.dart';
import 'package:rydr/features/ride/domain/usecases/start_trip.dart';
import 'package:rydr/features/ride/domain/usecases/watch_ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_stack.dart';

import '../../../../helpers/fake_tile_provider.dart';
import '../../../../helpers/pump_localized.dart';
import '../../ride_fixtures.dart';
import '../driver_trip_test_helpers.dart';
import '../trip_actions_test_helpers.dart';

class _MockWatchRide extends Mock implements WatchRide {}

class _MockHeadToPickup extends Mock implements HeadToPickup {}

class _MockMarkDriverArrived extends Mock implements MarkDriverArrived {}

class _MockStartTrip extends Mock implements StartTrip {}

class _MockCompleteTrip extends Mock implements CompleteTrip {}

class _MockTracking extends MockBloc<DriverTrackingEvent, DriverTrackingState>
    implements DriverTrackingBloc {}

void main() {
  late _MockStartTrip start;
  late StreamController<Result<Ride?>> feed;
  late DriverTripBloc bloc;
  late _MockTracking tracking;

  setUp(() {
    final watchRide = _MockWatchRide();
    start = _MockStartTrip();
    feed = StreamController<Result<Ride?>>();
    when(() => watchRide(sampleRideId)).thenAnswer((_) => feed.stream);
    when(() => start(sampleRideId)).thenAnswer(
      (_) async => const Err(NetworkFailure()),
    );
    tracking = _MockTracking();
    whenListen(
      tracking,
      const Stream<DriverTrackingState>.empty(),
      initialState: const DriverTrackingState(),
    );
    bloc = DriverTripBloc(
      watchRide,
      _MockHeadToPickup(),
      _MockMarkDriverArrived(),
      start,
      _MockCompleteTrip(),
      const DriverPayoutCalculator(),
    );
  });

  tearDown(() async {
    await bloc.close();
    await feed.close();
  });

  Future<void> pumpArrived(WidgetTester tester) async {
    bloc.add(const DriverTripSubscriptionRequested(sampleRideId));
    await tester.pumpLocalized(
      MultiBlocProvider(
        providers: [
          BlocProvider<DriverTripBloc>.value(value: bloc),
          BlocProvider<DriverTrackingBloc>.value(value: tracking),
        ],
        child: withTripActions(
          stubTripActionsCubit(),
          Scaffold(
            body: BlocBuilder<DriverTripBloc, dynamic>(
              builder: (context, state) => DriverTripStack(
                ride: tripRide(RideStatus.driverArrived),
                tileProvider: FakeTileProvider(),
              ),
            ),
          ),
        ),
      ),
    );
    feed.add(Ok(tripRide(RideStatus.driverArrived)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  Finder knob() => find.byIcon(Icons.chevron_right);

  Future<void> slide(WidgetTester tester) async {
    final gesture = await tester.startGesture(tester.getCenter(knob()));
    await gesture.moveBy(const Offset(240, 0));
    await tester.pump();
    await gesture.up();
    // The command fails before the next frame is built.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the slider resets after an instant failure and slides again', (
    tester,
  ) async {
    await pumpArrived(tester);
    final startX = tester.getCenter(knob()).dx;

    await slide(tester);

    verify(() => start(sampleRideId)).called(1);
    expect((tester.getCenter(knob()).dx - startX).abs(), lessThan(10));

    await slide(tester);

    verify(() => start(sampleRideId)).called(1);
  });

  testWidgets('an assistive tap works again after the failure', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpArrived(tester);
    await slide(tester);
    verify(() => start(sampleRideId)).called(1);

    tester.semantics.tap(find.semantics.byLabel('Slide to start trip'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();

    verify(() => start(sampleRideId)).called(1);
    handle.dispose();
  });
}
