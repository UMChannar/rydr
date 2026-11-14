import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_view.dart';

/// The rider's active ride. The router passes the `:rideId` path segment and
/// the bloc loads the ride itself.
class RidePage extends StatelessWidget {
  const RidePage({super.key, required this.rideId, this.tileProvider});

  final String rideId;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      key: ValueKey(rideId),
      providers: [
        BlocProvider(
          create: (_) => sl<RideBloc>()..add(RideSubscriptionRequested(rideId)),
        ),
        BlocProvider(create: (_) => sl<TripActionsCubit>()),
      ],
      child: RideView(rideId: rideId, tileProvider: tileProvider),
    );
  }
}
