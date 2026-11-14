import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

/// The pill at the top of the trip map: what is happening, where, and how
/// many minutes away the driver is. Announced to screen readers when it
/// changes.
class RideStatusBanner extends StatelessWidget {
  const RideStatusBanner({
    super.key,
    required this.status,
    required this.pickupName,
    this.eta,
    this.locationUnavailable = false,
  });

  final RideStatus status;
  final String pickupName;

  /// Time until the driver reaches the pickup; null hides it.
  final Duration? eta;

  /// Replaces the subtitle when the driver's position cannot be read.
  final bool locationUnavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final (title, subtitle) = switch (status) {
      _ => (l10n.rideBannerOnTheWayTitle, l10n.rideBannerMeetAt(pickupName)),
    };
    final detail = locationUnavailable
        ? l10n.rideLocationUnavailable
        : subtitle;
    final minutes = eta?.inMinutes;
    return Semantics(
      liveRegion: true,
      container: true,
      label: [
        title,
        detail,
        if (minutes != null) l10n.rideEtaSemantics(minutes),
      ].join('. '),
      child: ExcludeSemantics(
        child: Material(
          color: colors.surface,
          elevation: AppSizes.mapControlElevation,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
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
                        style: text.bodySmall?.copyWith(color: colors.muted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (minutes != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  DecoratedBox(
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
                          Text(l10n.rideEtaMinutesUnit, style: text.labelSmall),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
