import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_state.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trip_row.dart';
import 'package:rydr/features/ride_history/presentation/widgets/driver_trips_day_header.dart';

/// The filtered trips, a header and the rows for each day.
class DriverTripList extends StatelessWidget {
  const DriverTripList({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<DriverTripsBloc, DriverTripsState>(
      (bloc) => bloc.state,
    );
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      children: [
        for (final day in state.days) ...[
          DriverTripsDayHeader(day: day.day, kind: day.kind, rides: day.rides),
          for (final ride in day.rides) DriverTripRow(ride: ride),
        ],
      ],
    );
  }
}
