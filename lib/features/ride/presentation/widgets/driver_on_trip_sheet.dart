import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/duration_format.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/clock_tick.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_sheet_frame.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_stat_tile.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_end.dart';
import 'package:rydr/features/ride/presentation/widgets/sos_button.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

/// The sheet while the rider is in the car: where to drop them, the time and
/// distance left, how far along the trip is, the fare, elapsed time and ride
/// type, SOS and Complete trip. Without a [progress] (no live position) the
/// remaining figures and the bar are left out rather than shown stale.
class DriverOnTripSheet extends StatelessWidget {
  const DriverOnTripSheet({
    super.key,
    required this.ride,
    required this.progress,
    required this.submitting,
    required this.maxHeight,
    this.clock = const SystemClock(),
  });

  final Ride ride;
  final RouteProgress? progress;
  final bool submitting;
  final double maxHeight;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final live = progress;
    final startedAt = ride.startedAt;
    final canComplete = ride.status == RideStatus.inProgress && !submitting;
    return DriverTripSheetFrame(
      maxHeight: maxHeight,
      children: [
        Text(
          l10n.driverTripDroppingOff,
          style: text.labelLarge?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.xs),
        RideTripEnd(name: ride.dropoff.name, address: ride.dropoff.address),
        if (live != null) ...[
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.driverTripEtaDistance(
              l10n.tripDuration(live.remaining.inSeconds),
              DistanceFormatter.format(live.remainingMeters).label(l10n),
            ),
            style: text.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TripProgressBar(fraction: live.fraction),
        ],
        const SizedBox(height: AppSpacing.lg),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: DriverTripStatTile(
                  label: l10n.driverTripFare,
                  value: l10n.driverTripFareMethod(
                    l10n.money(ride.fare.total),
                    ride.paymentMethod.label(l10n),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: startedAt == null
                    ? DriverTripStatTile(
                        label: l10n.driverTripElapsed,
                        value: formatClock(Duration.zero),
                      )
                    : ClockTick(
                        clock: clock,
                        builder: (context, now) => DriverTripStatTile(
                          label: l10n.driverTripElapsed,
                          value: formatClock(now.difference(startedAt)),
                        ),
                      ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DriverTripStatTile(
                  label: l10n.driverTripRideType,
                  value: ride.rideType.label(l10n),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            SizedBox(
              height: AppSizes.buttonHeight,
              child: SosButton(
                onPressed: () =>
                    context.read<TripActionsCubit>().callEmergency(),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: l10n.driverTripComplete,
                isLoading: submitting,
                onPressed: canComplete
                    ? () => context.read<DriverTripBloc>().add(
                        const TripCompletionConfirmed(),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
