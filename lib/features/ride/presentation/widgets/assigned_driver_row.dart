import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_rating_badge.dart';
import 'package:rydr/features/ride/presentation/widgets/plate_badge.dart';

/// Who is driving: photo, name, rating, vehicle and plate. Shows a skeleton
/// while the card loads and a plain "Your driver" when it cannot be loaded.
class AssignedDriverRow extends StatelessWidget {
  const AssignedDriverRow({
    super.key,
    required this.status,
    required this.profile,
  });

  final DriverProfileStatus status;
  final DriverPublicProfile? profile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    if (status == DriverProfileStatus.loading) {
      return const _DriverRowSkeleton();
    }
    final card = profile;
    final vehicle = card?.vehicle;
    final rating = card?.rating;
    return Row(
      children: [
        ProfileAvatar(
          photoUrl: card?.photoUrl,
          name: card?.name,
          size: AppSizes.avatarSmall,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      card?.name ?? l10n.rideDriverFallbackName,
                      style: text.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (rating != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    DriverRatingBadge(rating: rating),
                  ],
                ],
              ),
              if (vehicle != null)
                Text(
                  l10n.rideVehicleLine(
                    vehicle.make,
                    vehicle.model,
                    vehicle.color.label(l10n),
                  ),
                  style: text.bodySmall?.copyWith(color: colors.muted),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
        if (vehicle != null) ...[
          const SizedBox(width: AppSpacing.md),
          Flexible(child: PlateBadge(plate: vehicle.plate)),
        ],
      ],
    );
  }
}

class _DriverRowSkeleton extends StatelessWidget {
  const _DriverRowSkeleton();

  @override
  Widget build(BuildContext context) {
    final raised = context.appColors.raised;
    BoxDecoration block(double radius) => BoxDecoration(
      color: raised,
      borderRadius: BorderRadius.circular(radius),
    );
    return Semantics(
      label: context.l10n.rideDriverLoadingSemantics,
      child: ExcludeSemantics(
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: raised, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: AppSizes.avatarSmall),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FractionallySizedBox(
                    widthFactor: 0.6,
                    child: DecoratedBox(
                      decoration: block(AppRadius.xs),
                      child: const SizedBox(height: AppSizes.skeletonTitle),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FractionallySizedBox(
                    widthFactor: 0.8,
                    child: DecoratedBox(
                      decoration: block(AppRadius.xs),
                      child: const SizedBox(height: AppSizes.skeletonSubtitle),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
