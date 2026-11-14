import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/trip_eta.dart';
import 'package:rydr/features/ride/presentation/widgets/sos_button.dart';

/// The pill at the top of the trip map: what is happening, where, and how
/// many minutes away the driver is; green once the driver has arrived, with a
/// dot during the trip and a tick when it is over. Announced to screen readers when it changes.
class RideStatusBanner extends StatelessWidget {
  const RideStatusBanner({
    super.key,
    required this.status,
    required this.pickupName,
    required this.dropoffName,
    this.profile,
    this.eta,
    this.locationUnavailable = false,
    this.onSos,
  });

  final RideStatus status;
  final String pickupName;
  final String dropoffName;

  /// The assigned driver; null when their details are not available.
  final DriverPublicProfile? profile;

  /// Time until the driver reaches the pickup; null hides it.
  final Duration? eta;

  /// Replaces the subtitle when the driver's position cannot be read.
  final bool locationUnavailable;

  /// Shows the SOS button, during the trip only.
  final VoidCallback? onSos;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final arrived = status == RideStatus.driverArrived;
    final onTrip = status == RideStatus.inProgress;
    final completed = status == RideStatus.completed;
    final driver = profile;
    final (title, subtitle) = switch (status) {
      RideStatus.driverArrived when driver != null => (
        l10n.rideBannerArrivedTitle(driver.name),
        l10n.rideBannerLookFor(
          driver.vehicle.color.label(l10n).toLowerCase(),
          driver.vehicle.model,
        ),
      ),
      RideStatus.driverArrived => (
        l10n.rideBannerArrivedFallback,
        l10n.rideBannerMeetAt(pickupName),
      ),
      RideStatus.inProgress => (l10n.rideBannerTripTitle, dropoffName),
      RideStatus.completed => (l10n.rideBannerCompletedTitle, dropoffName),
      _ => (l10n.rideBannerOnTheWayTitle, l10n.rideBannerMeetAt(pickupName)),
    };
    final detail = locationUnavailable && !arrived && !completed
        ? l10n.rideLocationUnavailable
        : subtitle;
    final remaining = arrived || onTrip || completed ? null : eta;
    final minutes = remaining == null
        ? null
        : TripEta.displayMinutes(remaining);
    return Material(
      color: colors.surface,
      elevation: AppSizes.mapControlElevation,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: arrived || completed ? colors.successContainer : null,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              if (arrived || completed) ...[
                Icon(Icons.check_circle, color: colors.success),
                const SizedBox(width: AppSpacing.md),
              ] else if (onTrip) ...[
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.success,
                  ),
                  child: const SizedBox.square(dimension: AppSizes.statusDot),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  label: '$title. $detail',
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          detail,
                          style: text.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (onTrip && onSos != null) ...[
                const SizedBox(width: AppSpacing.md),
                SosButton(onPressed: onSos!),
              ],
              if (minutes != null) ...[
                const SizedBox(width: AppSpacing.md),
                Semantics(
                  container: true,
                  label: l10n.rideEtaSemantics(minutes),
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.accentContainer,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('$minutes', style: text.titleLarge),
                            Text(
                              l10n.rideEtaMinutesUnit,
                              style: text.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
