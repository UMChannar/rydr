import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';

/// Tells the rider why the dot is missing: still looking for a fix, or
/// location is off (tap to turn it on).
class LocationStatusChip extends StatelessWidget {
  const LocationStatusChip({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return BlocBuilder<LocationBloc, LocationState>(
      buildWhen: (previous, current) =>
          previous.showFindingLocation != current.showFindingLocation ||
          previous.showLocationOff != current.showLocationOff,
      builder: (context, state) {
        final isOff = state.showLocationOff;
        if (!isOff && !state.showFindingLocation) {
          return const SizedBox.shrink();
        }
        return Material(
          color: colors.surface,
          shape: const StadiumBorder(),
          elevation: AppSizes.mapControlElevation,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: isOff
                ? () => context.read<LocationBloc>().add(
                    const LocationPromptReopened(),
                  )
                : null,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.mapControl),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isOff)
                      Icon(
                        Icons.location_off_outlined,
                        size: AppSizes.reasonIcon,
                        color: colors.danger,
                      )
                    else if (MediaQuery.disableAnimationsOf(context))
                      Icon(
                        Icons.location_searching,
                        size: AppSizes.reasonIcon,
                        color: colors.location,
                      )
                    else
                      const SizedBox.square(
                        dimension: AppSizes.reasonIcon,
                        child: CircularProgressIndicator(
                          strokeWidth: AppSizes.borderFocus,
                        ),
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: Text(
                        isOff
                            ? l10n.riderHomeLocationOff
                            : l10n.riderHomeFindingLocation,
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
