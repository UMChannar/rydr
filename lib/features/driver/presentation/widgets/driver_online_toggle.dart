import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

/// Filled "Go online" while offline, outlined "Go offline" while online.
/// Disabled during a change and for a driver without vehicle details.
class DriverOnlineToggle extends StatelessWidget {
  const DriverOnlineToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = context
        .select<DriverAvailabilityBloc, DriverAvailabilityStatus>(
          (bloc) => bloc.state.status,
        );
    final profile = context.select<UserProfileBloc, UserProfile?>(
      (bloc) => bloc.state.profile,
    );
    final goesOffline =
        status == DriverAvailabilityStatus.online ||
        status == DriverAvailabilityStatus.goingOffline;
    final transitioning =
        status == DriverAvailabilityStatus.goingOnline ||
        status == DriverAvailabilityStatus.goingOffline;
    final bloc = context.read<DriverAvailabilityBloc>();
    final VoidCallback? onPressed = switch (profile) {
      UserProfile(:final uid, driverDetails: final details?)
          when !transitioning =>
        () => bloc.add(
          goesOffline
              ? const DriverOfflineRequested()
              : DriverOnlineRequested(uid, details.rideType),
        ),
      _ => null,
    };
    final icon = transitioning
        ? Semantics(
            label: l10n.buttonLoadingSemantics,
            child: SizedBox.square(
              dimension: AppSizes.buttonSpinner,
              child: CircularProgressIndicator(
                strokeWidth: AppSizes.borderFocus,
                color: context.appColors.muted,
              ),
            ),
          )
        : const Icon(Icons.power_settings_new);
    final label = Flexible(
      child: Text(
        goesOffline ? l10n.driverGoOffline : l10n.driverGoOnline,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: AppSpacing.sm),
        label,
      ],
    );
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: goesOffline
          ? OutlinedButton(onPressed: onPressed, child: child)
          : FilledButton(onPressed: onPressed, child: child),
    );
  }
}
