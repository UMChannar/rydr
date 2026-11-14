import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/presentation/widgets/searching_radar.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_fare_row.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_ends.dart';

/// A ride waiting for a driver: what was booked, and that Rydr is looking.
class RideSearchingView extends StatelessWidget {
  const RideSearchingView({
    super.key,
    required this.ride,
    required this.onCancel,
  });

  final Ride ride;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SearchingRadar()),
            const SizedBox(height: AppSpacing.xl),
            Semantics(
              header: true,
              child: Text(l10n.rideSearchingTitle, style: text.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.rideSearchingMessage(ride.rideType.label(l10n)),
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: colors.outline),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RideTripEnds(pickup: ride.pickup, dropoff: ride.dropoff),
                    const Divider(height: AppSpacing.xl),
                    RideFareRow(ride: ride),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: AppSizes.buttonHeight,
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colorScheme.error,
                ),
                child: Text(l10n.rideCancelRequest),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
