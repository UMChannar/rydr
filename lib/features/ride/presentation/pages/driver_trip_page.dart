import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_view.dart';

/// The driver's trip after accepting a request. The router passes the
/// `:rideId` path segment and the bloc loads the ride itself.
class DriverTripPage extends StatelessWidget {
  const DriverTripPage({super.key, required this.rideId, this.tileProvider});

  final String rideId;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      key: ValueKey(rideId),
      providers: [
        BlocProvider(
          create: (_) =>
              sl<DriverTripBloc>()
                ..add(DriverTripSubscriptionRequested(rideId)),
        ),
        BlocProvider(create: (_) => sl<TripActionsCubit>()),
      ],
      child: DriverTripView(rideId: rideId, tileProvider: tileProvider),
    );
  }
}
