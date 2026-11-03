import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_home_view.dart';

/// The rider's home: a full-screen map with the destination sheet. The
/// location permission screen is a state of this page, not a route.
class RiderHomePage extends StatelessWidget {
  const RiderHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              sl<LocationBloc>()..add(const LocationCheckRequested()),
        ),
        BlocProvider(
          create: (_) => sl<NearbyDriversBloc>()
            ..add(
              const NearbyDriversSubscriptionRequested(
                AppConstants.defaultMapCenter,
              ),
            ),
        ),
      ],
      child: RiderHomeView(
        period: GreetingPeriod.of(sl<Clock>().now().toLocal()),
      ),
    );
  }
}
