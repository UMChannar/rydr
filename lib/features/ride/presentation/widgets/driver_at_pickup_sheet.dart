import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/duration_format.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/clock_tick.dart';
import 'package:rydr/core/widgets/slide_to_confirm.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_sheet_frame.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_end.dart';

/// The sheet while the driver waits at the pickup: how long they have waited,
/// where the trip goes and the slider that starts it. The slider is disabled
/// while a command is being sent.
class DriverAtPickupSheet extends StatelessWidget {
  const DriverAtPickupSheet({
    super.key,
    required this.ride,
    required this.submitting,
    required this.maxHeight,
    this.actionFailureId = 0,
    this.clock = const SystemClock(),
  });

  final Ride ride;
  final bool submitting;
  final double maxHeight;

  /// Changes whenever an action failed, which resets the slider.
  final int actionFailureId;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final arrivedAt = ride.arrivedAt;
    final canStart = ride.status == RideStatus.driverArrived && !submitting;
    return DriverTripSheetFrame(
      maxHeight: maxHeight,
      children: [
        if (arrivedAt != null) ...[
          ClockTick(
            clock: clock,
            builder: (context, now) => MergeSemantics(
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, color: colors.muted),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(l10n.driverTripElapsed, style: text.bodyMedium),
                  ),
                  Text(
                    formatClock(now.difference(arrivedAt)),
                    style: text.titleMedium?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: AppSpacing.xl),
        ],
        RideTripEnd(name: ride.dropoff.name, address: ride.dropoff.address),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.rideOptionsRouteStats(
            DistanceFormatter.format(
              ride.route.distanceMeters.toDouble(),
            ).label(l10n),
            l10n.tripDuration(ride.route.durationSeconds),
          ),
          style: text.bodyMedium?.copyWith(color: colors.muted),
        ),
        Text(
          l10n.driverTripFareMethod(
            l10n.money(ride.fare.total),
            ride.paymentMethod.label(l10n),
          ),
          style: text.bodyMedium?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.driverTripConfirmRider,
          textAlign: TextAlign.center,
          style: text.bodySmall?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.md),
        SlideToConfirm(
          label: l10n.driverTripSlideToStart,
          resetToken: actionFailureId,
          onConfirmed: canStart
              ? () => context.read<DriverTripBloc>().add(
                  const TripStartConfirmed(),
                )
              : null,
        ),
      ],
    );
  }
}
