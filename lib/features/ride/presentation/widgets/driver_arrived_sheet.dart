import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/cancellation_policy.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/assigned_driver_row.dart';
import 'package:rydr/features/ride/presentation/widgets/free_waiting_row.dart';
import 'package:rydr/features/ride/presentation/widgets/plate_card.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_actions_row.dart';

/// The bottom sheet once the driver is at the pickup: the plate to match, the
/// car, the free waiting time left and a way to cancel, with its fee. It
/// scrolls inside [maxHeight] when text is large.
class DriverArrivedSheet extends StatelessWidget {
  const DriverArrivedSheet({
    super.key,
    required this.profileStatus,
    required this.profile,
    required this.arrivedAt,
    required this.maxHeight,
    required this.onCancel,
    this.clock = const SystemClock(),
  });

  final DriverProfileStatus profileStatus;
  final DriverPublicProfile? profile;
  final DateTime? arrivedAt;
  final double maxHeight;
  final VoidCallback? onCancel;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final vehicle = profile?.vehicle;
    final fee = CancellationPolicy.feeFor(RideStatus.driverArrived);
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (vehicle != null) ...[
                  PlateCard(plate: vehicle.plate),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.rideVehicleLine(
                      vehicle.make,
                      vehicle.model,
                      vehicle.color.label(l10n),
                    ),
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.muted,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ] else
                  AssignedDriverRow(status: profileStatus, profile: profile),
                if (arrivedAt != null) ...[
                  const Divider(height: AppSpacing.xl),
                  FreeWaitingRow(arrivedAt: arrivedAt, clock: clock),
                ],
                const SizedBox(height: AppSpacing.md),
                TripActionsRow(phone: profile?.phone),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: onCancel,
                  style: TextButton.styleFrom(
                    foregroundColor: context.colorScheme.error,
                    minimumSize: const Size.fromHeight(AppSizes.tapTarget),
                  ),
                  child: Text(
                    l10n.rideCancelWithFee(l10n.money(fee)),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
