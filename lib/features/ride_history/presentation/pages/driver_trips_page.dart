import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trips_view.dart';

/// The driver's trip history.
class DriverTripsPage extends StatelessWidget {
  const DriverTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<UserProfileBloc>().state.profile?.uid;
    if (uid == null) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) =>
          sl<DriverTripsBloc>()..add(DriverTripsSubscriptionRequested(uid)),
      child: const DriverTripsView(),
    );
  }
}
