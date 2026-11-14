import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_sheet_frame.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_end.dart';

/// The sheet on the way to the pickup: the time and distance left, where the
/// rider waits, a shortcut to the maps app and I've arrived. I've arrived
/// stays disabled until the ride has moved to `driverArriving` and while a
/// command is being sent; if setting off failed, Retry replaces it. Without a [toPickup] (no position yet) the time and
/// distance are left out.
class DriverToPickupSheet extends StatelessWidget {
  const DriverToPickupSheet({
    super.key,
    required this.ride,
    required this.toPickup,
    required this.submitting,
    required this.maxHeight,
    this.headingFailed = false,
  });

  final Ride ride;
  final RouteProgress? toPickup;
  final bool submitting;
  final double maxHeight;

  /// Setting off for the pickup failed: Retry takes the place of I've arrived.
  final bool headingFailed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final left = toPickup;
    final canArrive = ride.status == RideStatus.driverArriving && !submitting;
    return DriverTripSheetFrame(
      maxHeight: maxHeight,
      children: [
        Text(
          l10n.driverTripPickingUp,
          style: text.labelLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        if (left != null) ...[
          Text(
            l10n.driverTripEtaDistance(
              l10n.tripDuration(left.remaining.inSeconds),
              DistanceFormatter.format(left.remainingMeters).label(l10n),
            ),
            style: text.headlineSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        RideTripEnd(
          name: ride.pickup.name.isEmpty
              ? l10n.placeSearchCurrentLocation
              : ride.pickup.name,
          address: ride.pickup.address,
        ),
        const SizedBox(height: AppSpacing.lg),
        OutlinedButton.icon(
          onPressed: () => context.read<TripActionsCubit>().openDirections(
            ride.pickup.coordinates,
          ),
          icon: const Icon(Icons.navigation_outlined),
          label: Text(l10n.driverTripOpenInMaps),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.tapTarget),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (headingFailed)
          AppButton(
            label: l10n.driverTripRetry,
            onPressed: () => context.read<DriverTripBloc>().add(
              const DriverTripHeadingRequested(),
            ),
          )
        else
          AppButton(
            label: l10n.driverTripArrived,
            isLoading: submitting,
            onPressed: canArrive
                ? () => context.read<DriverTripBloc>().add(
                    const DriverArrivalConfirmed(),
                  )
                : null,
          ),
      ],
    );
  }
}
