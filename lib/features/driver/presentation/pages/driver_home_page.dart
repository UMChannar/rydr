import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_home_view.dart';

/// The driver's home: availability and the incoming requests it feeds.
class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<DriverAvailabilityBloc>()),
        BlocProvider(create: (_) => sl<IncomingRequestBloc>()),
      ],
      child: const DriverHomeView(),
    );
  }
}
