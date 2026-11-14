import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';

/// A status dot with the driver's state and what happens next.
class DriverStatusHeader extends StatelessWidget {
  const DriverStatusHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final status = context
        .select<DriverAvailabilityBloc, DriverAvailabilityStatus>(
          (bloc) => bloc.state.status,
        );
    final hasAccepted = context.select<IncomingRequestBloc, bool>(
      (bloc) => bloc.state.acceptedRideId != null,
    );
    final (title, subtitle) = switch (status) {
      DriverAvailabilityStatus.online => (
        l10n.driverStatusOnlineTitle,
        hasAccepted
            ? l10n.driverStatusTripAccepted
            : l10n.driverStatusOnlineSubtitle,
      ),
      DriverAvailabilityStatus.offline => (
        l10n.driverStatusOfflineTitle,
        l10n.driverStatusOfflineSubtitle,
      ),
      DriverAvailabilityStatus.goingOnline => (
        l10n.driverStatusGoingOnline,
        l10n.driverStatusOnlineSubtitle,
      ),
      DriverAvailabilityStatus.goingOffline => (
        l10n.driverStatusGoingOffline,
        l10n.driverStatusOfflineSubtitle,
      ),
    };
    final dot = status == DriverAvailabilityStatus.online
        ? colors.success
        : colors.muted;
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: dot,
              boxShadow: [
                BoxShadow(
                  color: dot.withValues(alpha: AppOpacity.tintStrong),
                  spreadRadius: AppSizes.driverStatusRing,
                ),
              ],
            ),
            child: const SizedBox.square(dimension: AppSizes.driverStatusDot),
          ),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.titleLarge),
              Text(
                subtitle,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
