import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/app_text_field.dart';
import 'package:rydr/core/widgets/step_progress_bar.dart';
import 'package:rydr/features/profile/domain/entities/profile_field.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_field_error_message.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_setup_layout.dart';
import 'package:rydr/features/profile/presentation/widgets/verified_phone_field.dart';

/// The last of three sign-up steps for a rider (role select was the second).
class RiderProfileForm extends StatelessWidget {
  const RiderProfileForm({
    super.key,
    required this.state,
    required this.phoneNumber,
  });

  final ProfileFormState state;
  final String phoneNumber;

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
          StepProgressBar(
            current: 3,
            total: 3,
            semanticsLabel: l10n.profileSetupStepSemantics(3, 3),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(l10n.riderSetupTitle, style: text.headlineLarge),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.riderSetupSubtitle,
            style: text.bodyLarge?.copyWith(color: context.appColors.muted),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: AvatarPicker(
              photoUrl: state.photoUrl,
              name: state.draft.name,
              size: AppSizes.avatarLarge,
              isBusy: state.isPickingPhoto,
              enabled: !state.isSaving,
              onSourceSelected: (source) =>
                  bloc.add(ProfilePhotoRequested(source)),
            ),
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
            label: l10n.profileEmailLabel,
            labelSuffix: l10n.profileEmailOptional,
            initialValue: state.draft.email,
            hintText: l10n.profileEmailHint,
            errorText: errorFor(ProfileField.email),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            onChanged: (v) =>
                bloc.add(ProfileFieldChanged(ProfileField.email, v)),
          ),
          const SizedBox(height: AppSpacing.lg),
          VerifiedPhoneField(phoneNumber: phoneNumber),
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
