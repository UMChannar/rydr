import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/app_text_field.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:rydr/features/profile/presentation/widgets/cnic_input_formatter.dart';
import 'package:rydr/features/profile/presentation/widgets/demo_data_notice.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_setup_header.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_field_error_message.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_setup_layout.dart';

/// Step 1 of 2 for a driver: who they are.
class DriverPersonalStep extends StatelessWidget {
  const DriverPersonalStep({super.key, required this.state});

  final ProfileFormState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final bloc = context.read<ProfileFormBloc>();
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
          const DriverSetupHeader(step: 1),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              AvatarPicker(
                photoUrl: state.photoUrl,
                name: state.draft.name,
                size: AppSizes.avatarMedium,
                isBusy: state.isPickingPhoto,
                enabled: !state.isSaving,
                onSourceSelected: (source) =>
                    bloc.add(ProfilePhotoRequested(source)),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.driverPersonalTitle, style: text.headlineMedium),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.driverPersonalSubtitle,
                      style: text.bodySmall?.copyWith(
                        color: context.appColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            enabled: !state.isSaving,
            label: l10n.profileNameLabel,
            initialValue: state.draft.name,
            errorText: errorFor(ProfileField.name),
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            onChanged: (v) =>
                bloc.add(ProfileFieldChanged(ProfileField.name, v)),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            enabled: !state.isSaving,
            label: l10n.profileCnicLabel,
            initialValue: state.draft.cnic,
            hintText: l10n.profileCnicHint,
            errorText: errorFor(ProfileField.cnic),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            inputFormatters: const [CnicInputFormatter()],
            onChanged: (v) =>
                bloc.add(ProfileFieldChanged(ProfileField.cnic, v)),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(
            enabled: !state.isSaving,
            label: l10n.profileLicenceLabel,
            initialValue: state.draft.licenceNumber,
            errorText: errorFor(ProfileField.licence),
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.characters,
            onChanged: (v) =>
                bloc.add(ProfileFieldChanged(ProfileField.licence, v)),
          ),
          const SizedBox(height: AppSpacing.lg),
          const DemoDataNotice(),
        ],
      ),
      bottom: AppButton(
        label: l10n.driverNextVehicle,
        trailingIcon: Icons.arrow_forward,
        onPressed: () => bloc.add(const ProfilePersonalStepSubmitted()),
      ),
    );
  }
}
