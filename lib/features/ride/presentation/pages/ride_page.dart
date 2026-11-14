import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_view.dart';

/// The rider's active ride. The router passes the `:rideId` path segment and
/// the bloc loads the ride itself.
class RidePage extends StatelessWidget {
  const RidePage({super.key, required this.rideId});

  final String rideId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey(rideId),
      create: (_) => sl<RideBloc>()..add(RideSubscriptionRequested(rideId)),
      child: RideView(rideId: rideId),
    );
  }
}
