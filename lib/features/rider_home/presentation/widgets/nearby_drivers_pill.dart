import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_state.dart';

/// "6 drivers nearby" and its loading, empty and failed variants. Tapping it
/// when drivers could not be loaded tries again.
class NearbyDriversPill extends StatelessWidget {
  const NearbyDriversPill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return BlocBuilder<NearbyDriversBloc, NearbyDriversState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.drivers.length != current.drivers.length,
      builder: (context, state) {
        final (label, dotColor) = switch (state.status) {
          NearbyDriversStatus.success => (
            l10n.riderHomeDriversNearby(state.drivers.length),
            colors.success,
          ),
          NearbyDriversStatus.empty => (l10n.riderHomeNoDrivers, colors.muted),
          NearbyDriversStatus.failure => (
            l10n.riderHomeDriversUnavailable,
            colors.danger,
          ),
          _ => (l10n.riderHomeFindingDrivers, colors.muted),
        };
        final retry = state.status == NearbyDriversStatus.failure
            ? () => context.read<NearbyDriversBloc>().add(
                NearbyDriversSubscriptionRequested(
                  state.center ?? AppConstants.defaultMapCenter,
                ),
              )
            : null;
        return Material(
          color: colors.surface,
          shape: const StadiumBorder(),
          elevation: AppSizes.mapControlElevation,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: retry,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.mapControl),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                      ),
                      child: const SizedBox.square(
                        dimension: AppSizes.statusDot,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
