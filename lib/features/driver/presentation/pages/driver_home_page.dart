import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_home_view.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

/// The driver's home: availability, the incoming requests it feeds and the
/// day's earnings.
class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<UserProfileBloc>().state.profile?.uid;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DriverAvailabilityBloc>()),
        BlocProvider(create: (_) => sl<IncomingRequestBloc>()),
        BlocProvider(
          create: (_) {
            final bloc = sl<EarningsBloc>();
            if (uid != null) bloc.add(EarningsSubscriptionRequested(uid));
            return bloc;
          },
        ),
      ],
      child: const DriverHomeView(),
    );
  }
}
