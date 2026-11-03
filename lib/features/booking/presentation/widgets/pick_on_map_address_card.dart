import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_state.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/place_target_l10n.dart';

/// The bottom sheet of the map pick screen: the address under the pin and the
/// confirm button. Confirming returns the place to whoever opened the screen.
class PickOnMapAddressCard extends StatefulWidget {
  const PickOnMapAddressCard({
    super.key,
    required this.target,
    this.distanceOrigin,
  });

  final PlaceTarget target;

  /// When set, the sheet shows how far the pin is from here.
  final Coordinates? distanceOrigin;

  @override
  State<PickOnMapAddressCard> createState() => _PickOnMapAddressCardState();
}

class _PickOnMapAddressCardState extends State<PickOnMapAddressCard> {
  /// Set on the first confirm, so a second tap cannot pop another route.
  bool _confirmed = false;

  @override
  Widget build(BuildContext context) {
    final target = widget.target;
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return BlocBuilder<PickOnMapBloc, PickOnMapState>(
      builder: (context, state) {
        final isFailure = state.status == PickOnMapStatus.failure;
        final place = state.status == PickOnMapStatus.success
            ? state.place
            : null;
        final title = isFailure
            ? l10n.pickOnMapPinnedLocation
            : place?.name ?? l10n.pickOnMapFinding;
        final origin = widget.distanceOrigin;
        final center = state.center;
        final distance = origin != null && center != null && !isFailure
            ? l10n.pickOnMapDistanceAway(
                DistanceFormatter.format(
                  GeoMath.distanceMeters(origin, center),
                ).label(l10n),
              )
            : null;
        final subtitle = isFailure
            ? l10n.pickOnMapAddressUnavailable
            : [
                if (place != null && place.address.isNotEmpty) place.address,
                ?distance,
              ].join(' · ');
        return Material(
          color: colors.surface,
          elevation: AppSizes.sheetElevation,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.sheetTop,
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.handle,
                        borderRadius: BorderRadius.circular(
                          AppSizes.dragHandle.height,
                        ),
                      ),
                      child: SizedBox.fromSize(size: AppSizes.dragHandle),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    target.pickLabel(l10n).toUpperCase(),
                    style: text.labelMedium?.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.accentContainer,
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                        ),
                        child: SizedBox.square(
                          dimension: AppSizes.placeTileLarge,
                          child: Icon(
                            Icons.place_outlined,
                            color: colors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleLarge?.copyWith(
                                color: place == null && !isFailure
                                    ? colors.muted
                                    : colors.ink,
                              ),
                            ),
                            if (subtitle.isNotEmpty)
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: text.bodyMedium?.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (isFailure)
                        IconButton(
                          tooltip: l10n.errorViewRetry,
                          onPressed: () => context.read<PickOnMapBloc>().add(
                            const PickOnMapRetried(),
                          ),
                          icon: const Icon(Icons.refresh),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppButton(
                    label: target.confirmLabel(l10n),
                    onPressed: state.canConfirm && !_confirmed
                        ? () {
                            if (_confirmed) return;
                            setState(() => _confirmed = true);
                            context.pop(
                              state.placeForConfirm(
                                l10n.pickOnMapPinnedLocation,
                              ),
                            );
                          }
                        : null,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
