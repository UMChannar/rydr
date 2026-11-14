import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_fare_row.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_ends.dart';

/// A ride a driver has accepted. Until live tracking arrives this only says
/// so, keeps the trip summary and still lets the rider cancel.
class RideDriverFoundView extends StatelessWidget {
  const RideDriverFoundView({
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
            ExcludeSemantics(
              child: Icon(
                Icons.check_circle_outline,
                size: AppSizes.feedbackIcon,
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Semantics(
              header: true,
              child: Text(l10n.rideDriverFoundTitle, style: text.headlineSmall),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.rideDriverFoundMessage,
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
