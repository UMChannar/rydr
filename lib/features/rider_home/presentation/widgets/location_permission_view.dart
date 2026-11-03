import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_button_themes.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/widgets/permission_prompt_mode.dart';
import 'package:rydr/features/rider_home/presentation/widgets/permission_pulse_visual.dart';
import 'package:rydr/features/rider_home/presentation/widgets/permission_reason_row.dart';

/// Asks for location, or explains how to turn it back on. Scrolls when the
/// screen is short or the text is large.
class LocationPermissionView extends StatelessWidget {
  const LocationPermissionView({super.key, required this.mode});

  final PermissionPromptMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final bloc = context.read<LocationBloc>();
    final isRequesting = context.select<LocationBloc, bool>(
      (bloc) => bloc.state.isRequesting,
    );
    final (title, body) = switch (mode) {
      PermissionPromptMode.ask => (
        l10n.locationPermissionAskTitle,
        l10n.locationPermissionAskBody,
      ),
      PermissionPromptMode.blocked => (
        l10n.locationPermissionBlockedTitle,
        l10n.locationPermissionBlockedBody,
      ),
      PermissionPromptMode.servicesOff => (
        l10n.locationServicesOffTitle,
        l10n.locationServicesOffBody,
      ),
    };
    final (settingsLabel, settingsTarget) = switch (mode) {
      PermissionPromptMode.servicesOff => (
        l10n.locationServicesOpenSettings,
        LocationSettingsTarget.device,
      ),
      _ => (l10n.locationPermissionOpenSettings, LocationSettingsTarget.app),
    };
    final isAsk = mode == PermissionPromptMode.ask;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xl,
            AppSpacing.xxl,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - AppSpacing.xl - AppSpacing.xxl,
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    // Positioned children add no intrinsic height, so only the
                    // spacer sets the minimum and the visual shrinks into
                    // whatever room the text and buttons leave.
                    child: Stack(
                      children: [
                        const SizedBox(height: AppSizes.permissionVisualMin),
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: PermissionPulseVisual(denied: !isAsk),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(title, style: context.textTheme.headlineLarge),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    body,
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: colors.muted,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (isAsk) ...[
                    PermissionReasonRow(
                      icon: Icons.my_location_outlined,
                      label: l10n.locationPermissionReasonPickup,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PermissionReasonRow(
                      icon: Icons.directions_car_outlined,
                      label: l10n.locationPermissionReasonDrivers,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PermissionReasonRow(
                      icon: Icons.navigation_outlined,
                      label: l10n.locationPermissionReasonTracking,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton(
                      label: l10n.locationPermissionAllow,
                      isLoading: isRequesting,
                      onPressed: () =>
                          bloc.add(const LocationPermissionRequested()),
                    ),
                  ] else
                    SizedBox(
                      height: AppSizes.buttonHeight,
                      child: FilledButton.icon(
                        style: AppButtonThemes.strong(colors),
                        onPressed: () =>
                            bloc.add(LocationSettingsRequested(settingsTarget)),
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(
                          settingsLabel,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    style: isAsk
                        ? TextButton.styleFrom(foregroundColor: colors.muted)
                        : null,
                    onPressed: () => bloc.add(const LocationPromptDismissed()),
                    child: Text(
                      isAsk
                          ? l10n.locationPermissionNotNow
                          : l10n.locationPermissionEnterManually,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
