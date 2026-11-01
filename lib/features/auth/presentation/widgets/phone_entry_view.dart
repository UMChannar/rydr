import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/app_logo.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_event.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_state.dart';
import 'package:rydr/features/auth/presentation/widgets/country_code_button.dart';
import 'package:rydr/features/auth/presentation/widgets/phone_number_field.dart';
import 'package:rydr/features/auth/presentation/widgets/terms_notice.dart';

class PhoneEntryView extends StatelessWidget {
  const PhoneEntryView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final muted = context.appColors.muted;
    final bloc = context.read<PhoneEntryBloc>();
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xl * 2,
              ),
              child: BlocBuilder<PhoneEntryBloc, PhoneEntryState>(
                builder: (context, state) => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppLogo(),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(l10n.phoneEntryTitle, style: text.headlineLarge),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.phoneEntrySubtitle,
                          style: text.bodyLarge?.copyWith(color: muted),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(
                          l10n.phoneEntryLabel,
                          style: text.labelMedium?.copyWith(color: muted),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CountryCodeButton(
                              country: state.country,
                              enabled: !state.isSubmitting,
                              onChanged: (c) => bloc.add(CountryChanged(c)),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: PhoneNumberField(
                                country: state.country,
                                enabled: !state.isSubmitting,
                                initialValue: state.input,
                                error: state.inputError,
                                failureMessage: state.failure?.message,
                                onChanged: (v) =>
                                    bloc.add(PhoneNumberChanged(v)),
                                onSubmitted: () =>
                                    bloc.add(const PhoneSubmitted()),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.phoneEntrySmsNotice,
                          style: text.bodySmall?.copyWith(color: muted),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: Column(
                        children: [
                          AppButton(
                            label: l10n.phoneEntrySendCode,
                            trailingIcon: Icons.arrow_forward,
                            isLoading: state.isSubmitting,
                            // Stays non-null while submitting so the button keeps its enabled
                            // look; AppButton ignores taps and the bloc drops duplicates.
                            onPressed: state.canSubmit || state.isSubmitting
                                ? () => bloc.add(const PhoneSubmitted())
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const TermsNotice(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
