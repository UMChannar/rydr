import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/app_text_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';
import 'package:rydr/features/profile/domain/entities/vehicle_color.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_setup_header.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_field_error_message.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_setup_layout.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_option.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_swatch.dart';

/// Step 2 of 2 for a driver: their vehicle.
class DriverVehicleStep extends StatelessWidget {
  const DriverVehicleStep({super.key, required this.state});

  final ProfileFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final muted = context.appColors.muted;
    final bloc = context.read<ProfileFormBloc>();
    final draft = state.draft;
    String? errorFor(ProfileField field) {
      final error = state.errors[field];
      return error == null
          ? null
          : profileFieldErrorMessage(l10n, field, error);
    }

    return ProfileSetupLayout(
      top: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DriverSetupHeader(
            step: 2,
            onBack: state.isSaving
                ? null
                : () => bloc.add(const ProfileStepBackRequested()),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.driverVehicleTitle, style: text.headlineMedium),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.profileRideTypeLabel,
            style: text.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            container: true,
            label: l10n.profileRideTypeLabel,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final type in RideType.values) ...[
                  if (type != RideType.values.first)
                    const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: RideTypeOption(
                      label: type.label(l10n),
                      hint: type.hint(l10n),
                      selected: draft.rideType == type,
                      enabled: !state.isSaving,
                      onTap: () => bloc.add(ProfileRideTypeSelected(type)),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  enabled: !state.isSaving,
                  label: l10n.vehicleMakeLabel,
                  initialValue: draft.vehicleMake,
                  errorText: errorFor(ProfileField.vehicleMake),
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (v) => bloc.add(
                    ProfileFieldChanged(ProfileField.vehicleMake, v),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppTextField(
                  enabled: !state.isSaving,
                  label: l10n.vehicleModelLabel,
                  initialValue: draft.vehicleModel,
                  errorText: errorFor(ProfileField.vehicleModel),
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (v) => bloc.add(
                    ProfileFieldChanged(ProfileField.vehicleModel, v),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.vehicleColorLabel(draft.vehicleColor.label(l10n)),
            style: text.labelMedium?.copyWith(color: muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          Semantics(
            container: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final color in VehicleColor.values)
                  VehicleColorSwatch(
                    color: color.swatch,
                    label: color.label(l10n),
                    selected: draft.vehicleColor == color,
                    enabled: !state.isSaving,
                    onTap: () => bloc.add(ProfileVehicleColorSelected(color)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            enabled: !state.isSaving,
            label: l10n.vehiclePlateLabel,
            initialValue: draft.plate,
            errorText: errorFor(ProfileField.plate),
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.characters,
            onChanged: (v) =>
                bloc.add(ProfileFieldChanged(ProfileField.plate, v)),
          ),
        ],
      ),
      bottom: AppButton(
        label: l10n.profileFinishSetup,
        isLoading: state.isSaving,
        onPressed: () => bloc.add(const ProfileFormSubmitted()),
      ),
    );
  }
}
