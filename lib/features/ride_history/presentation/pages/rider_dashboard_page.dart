import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_event.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_dashboard_view.dart';

/// The rider's spending summary.
class RiderDashboardPage extends StatelessWidget {
  const RiderDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<UserProfileBloc>().state.profile?.uid;
    if (uid == null) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) =>
          sl<RiderDashboardBloc>()
            ..add(RiderDashboardSubscriptionRequested(uid)),
      child: const RiderDashboardView(),
    );
  }
}
