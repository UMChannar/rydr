import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/widgets/collect_cash_view.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_stack.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_unavailable_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_loading_view.dart';

/// What the driver's trip screen shows for the ride's status: the map and
/// sheet while the trip runs, the cash screen once it is completed and the
/// unavailable view for any other status.
class DriverTripBody extends StatelessWidget {
  const DriverTripBody({
    super.key,
    required this.ride,
    required this.payout,
    this.tileProvider,
  });

  final Ride ride;
  final DriverPayout? payout;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final payout = this.payout;
    return switch (ride.status) {
      RideStatus.accepted ||
      RideStatus.driverArriving ||
      RideStatus.driverArrived ||
      RideStatus.inProgress =>
        ride.driverId == null
            ? const RideLoadingView()
            : BlocProvider(
                key: ValueKey(ride.id),
                create: (_) => sl<DriverTrackingBloc>()
                  ..add(
                    DriverTrackingStarted(
                      driverId: ride.driverId!,
                      pickup: ride.pickup.coordinates,
                      rideType: ride.rideType,
                      tripRoute: ride.route,
                      loadProfile: false,
                    ),
                  ),
                child: DriverTripStack(ride: ride, tileProvider: tileProvider),
              ),
      RideStatus.completed when payout != null => CollectCashView(
        ride: ride,
        payout: payout,
      ),
      RideStatus.completed => const RideLoadingView(),
      _ => const DriverTripUnavailableView(),
    };
  }
}
