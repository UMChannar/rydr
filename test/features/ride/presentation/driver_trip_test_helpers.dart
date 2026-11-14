import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';

import '../ride_fixtures.dart';
import 'trip_actions_test_helpers.dart';

class MockDriverTripBloc extends MockBloc<DriverTripEvent, DriverTripState>
    implements DriverTripBloc {}

/// 14:00 UTC on the day of [sampleRide].
final tripStart = DateTime.utc(2026, 11, 8, 14, 10);

/// [sampleRide] (Rs 520, Centaurus Mall to Faisal Mosque) accepted by
/// `driver-1` and moved to [status], with the times that status implies.
Ride tripRide(
  RideStatus status, {
  PaymentMethod payment = const CashPayment(),
}) {
  final reachedPickup = switch (status) {
    RideStatus.driverArrived ||
    RideStatus.inProgress ||
    RideStatus.completed => true,
    _ => false,
  };
  final onTrip =
      status == RideStatus.inProgress || status == RideStatus.completed;
  return Ride(
    id: sampleRideId,
    riderId: sampleRide.riderId,
    status: status,
    driverId: 'driver-1',
    pickup: sampleRide.pickup,
    dropoff: sampleRide.dropoff,
    rideType: sampleRide.rideType,
    route: sampleRide.route,
    fare: sampleRide.fare,
    paymentMethod: payment,
    requestedAt: sampleRide.requestedAt,
    arrivedAt: reachedPickup ? tripStart : null,
    startedAt: onTrip ? tripStart.add(const Duration(minutes: 3)) : null,
    completedAt: status == RideStatus.completed
        ? tripStart.add(const Duration(minutes: 28))
        : null,
  );
}

/// Provides a mock trip bloc in [state] and a quiet trip actions cubit.
Widget withDriverTrip(
  DriverTripBloc bloc,
  TripActionsCubit actions,
  Widget child,
) => BlocProvider<DriverTripBloc>.value(
  value: bloc,
  child: withTripActions(actions, child),
);

MockDriverTripBloc stubDriverTripBloc(DriverTripState state) {
  final bloc = MockDriverTripBloc();
  whenListen(
    bloc,
    const Stream<DriverTripState>.empty(),
    initialState: state,
  );
  return bloc;
}
