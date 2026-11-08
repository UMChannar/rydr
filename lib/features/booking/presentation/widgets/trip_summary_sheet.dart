import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/widgets/confirm_ride_button.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_options_section.dart';
import 'package:rydr/features/booking/presentation/widgets/route_stats_line.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_ends_section.dart';

/// Replaces the "Where to?" sheet once a drop-off is chosen: the two ends of
/// the trip (tap to change either), the route stats, the ride types with
/// their fares and the confirm button. The middle scrolls on short screens;
/// the confirm button stays in view.
class TripSummarySheet extends StatelessWidget {
  const TripSummarySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final maxHeight =
        MediaQuery.sizeOf(context).height * AppSizes.tripSheetMaxHeightFactor;
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.handle,
                      borderRadius: BorderRadius.circular(
                        AppSizes.dragHandle.height,
                      ),
                    ),
                    child: SizedBox.fromSize(size: AppSizes.dragHandle),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.rideOptionsTitle,
                        style: context.textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.tripSummaryClear,
                      onPressed: () => context.read<BookingBloc>().add(
                        const BookingCleared(),
                      ),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TripEndsSection(),
                        RouteStatsLine(),
                        RideOptionsSection(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const ConfirmRideButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
