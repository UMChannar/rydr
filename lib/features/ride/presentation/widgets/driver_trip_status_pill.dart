import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// The pill at the top of the driver's trip map: which step the trip is at.
/// Green once the driver is at the pickup, with a dot while on the trip.
/// Announced to screen readers when it changes.
class DriverTripStatusPill extends StatelessWidget {
  const DriverTripStatusPill({super.key, required this.status});

  final RideStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final title = switch (status) {
      RideStatus.driverArrived => l10n.driverTripAtPickup,
      RideStatus.inProgress => l10n.driverTripOnTrip,
      _ => l10n.driverTripHeading,
    };
    final arrived = status == RideStatus.driverArrived;
    return Material(
      color: colors.surface,
      elevation: AppSizes.mapControlElevation,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: arrived ? colors.successContainer : null,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (arrived)
                Icon(Icons.check_circle, color: colors.success)
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: status == RideStatus.inProgress
                        ? colors.success
                        : colors.accent,
                  ),
                  child: const SizedBox.square(dimension: AppSizes.statusDot),
                ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  label: title,
                  child: ExcludeSemantics(
                    child: Text(
                      title,
                      style: context.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
