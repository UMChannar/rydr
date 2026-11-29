import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride_history/domain/entities/trip_filter.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/driver_trips_event.dart';

/// All / Completed / Cancelled.
class TripFilterChips extends StatelessWidget {
  const TripFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = context.select<DriverTripsBloc, TripFilter>(
      (bloc) => bloc.state.filter,
    );
    String label(TripFilter filter) => switch (filter) {
      TripFilter.all => l10n.tripFilterAll,
      TripFilter.completed => l10n.tripFilterCompleted,
      TripFilter.cancelled => l10n.tripFilterCancelled,
    };
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final filter in TripFilter.values)
          ChoiceChip(
            label: Text(label(filter)),
            selected: filter == selected,
            onSelected: (_) => context.read<DriverTripsBloc>().add(
              DriverTripsFilterSelected(filter),
            ),
          ),
      ],
    );
  }
}
