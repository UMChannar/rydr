import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_state.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trip_list.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trips_skeleton.dart';
import 'package:rydr/features/ride_history/presentation/widgets/trip_filter_chips.dart';

/// The trip history screen: filters on top, then the trips by day.
class DriverTripsView extends StatelessWidget {
  const DriverTripsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = context.select<DriverTripsBloc, DriverTripsStatus>(
      (bloc) => bloc.state.status,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverTripsTitle)),
      body: switch (status) {
        DriverTripsStatus.failure => ErrorView(
          message: l10n.driverTripsErrorTitle,
          onRetry: () => context.read<DriverTripsBloc>().add(
            const DriverTripsRetryRequested(),
          ),
        ),
        _ => SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const TripFilterChips(),
                Expanded(
                  child: switch (status) {
                    DriverTripsStatus.initial ||
                    DriverTripsStatus.loading => const SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: DriverTripsSkeleton(),
                    ),
                    DriverTripsStatus.empty => EmptyView(
                      icon: Icons.history,
                      title: l10n.driverTripsEmptyTitle,
                      message: l10n.driverTripsEmptyMessage,
                    ),
                    _ => const DriverTripList(),
                  },
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}
