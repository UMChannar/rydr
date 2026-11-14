import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/assigned_driver_row.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_ends.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_actions_row.dart';

/// The bottom sheet while the driver is on the way: who is coming, how to
/// reach them, the trip ends and a way to cancel. It scrolls inside [maxHeight] when text is large.
class DriverAssignedSheet extends StatelessWidget {
  const DriverAssignedSheet({
    super.key,
    required this.profileStatus,
    required this.profile,
    required this.pickup,
    required this.dropoff,
    required this.shareText,
    required this.maxHeight,
    required this.onCancel,
  });

  final DriverProfileStatus profileStatus;
  final DriverPublicProfile? profile;
  final Place pickup;
  final Place dropoff;

  /// What the Share button sends.
  final String shareText;
  final double maxHeight;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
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
                AssignedDriverRow(status: profileStatus, profile: profile),
                const SizedBox(height: AppSpacing.md),
                TripActionsRow(
                  phone: profile?.phone,
                  shareLabel: context.l10n.rideShareTrip,
                  shareText: shareText,
                ),
                const Divider(height: AppSpacing.xl),
                RideTripEnds(pickup: pickup, dropoff: dropoff),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: AppSizes.tapTarget,
                  child: TextButton(
                    onPressed: onCancel,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colorScheme.error,
                    ),
                    child: Text(context.l10n.rideCancelTrip),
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
