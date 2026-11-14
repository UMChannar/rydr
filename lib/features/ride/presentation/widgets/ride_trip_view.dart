import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_stack.dart';

/// A ride with an assigned driver: a full-screen map, a status banner and a
/// sheet. Key it by the ride id so the tracking survives status changes.
class RideTripView extends StatelessWidget {
  const RideTripView({
    super.key,
    required this.ride,
    required this.onCancel,
    this.tileProvider,
  });

  final Ride ride;
  final VoidCallback? onCancel;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DriverTrackingBloc>()
        ..add(
          DriverTrackingStarted(
            driverId: ride.driverId ?? '',
            pickup: ride.pickup.coordinates,
            rideType: ride.rideType,
            tripRoute: ride.route,
          ),
        ),
      child: RideTripStack(
        ride: ride,
        onCancel: onCancel,
        tileProvider: tileProvider,
      ),
    );
  }
}
