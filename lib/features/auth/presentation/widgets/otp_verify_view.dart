import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_event.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_state.dart';
import 'package:rydr/features/auth/presentation/widgets/demo_code_hint.dart';
import 'package:rydr/features/auth/presentation/widgets/otp_code_input.dart';
import 'package:rydr/features/auth/presentation/widgets/privacy_note.dart';
import 'package:rydr/features/auth/presentation/widgets/resend_code_row.dart';

class OtpVerifyView extends StatelessWidget {
  const OtpVerifyView({super.key});

  void _goBack(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(Routes.phoneEntry);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final muted = context.appColors.muted;
    final bloc = context.read<OtpVerifyBloc>();
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xl * 2,
              ),
              child: BlocBuilder<OtpVerifyBloc, OtpVerifyState>(
                builder: (context, state) {
                  final challenge = state.challenge;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton.outlined(
                            tooltip: l10n.backTooltip,
                            onPressed: () => _goBack(context),
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(l10n.otpTitle, style: text.headlineLarge),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                l10n.otpSubtitle(
                                  OtpVerifyState.codeLength,
                                  challenge?.phoneNumber.formatted ?? '',
                                ),
                                style: text.bodyLarge?.copyWith(color: muted),
                              ),
                              TextButton(
                                onPressed: () => _goBack(context),
                                child: Text(l10n.otpEditNumber),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          OtpCodeInput(
                            code: state.code,
                            length: OtpVerifyState.codeLength,
                            hasError: state.failure != null,
                            onChanged: (v) => bloc.add(OtpCodeChanged(v)),
                          ),
                          if (state.failure != null) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              state.failure!.message,
                              style: text.bodyMedium?.copyWith(
                                color: context.colorScheme.error,
                              ),
                            ),
                          ],
                          if (challenge?.demoCode != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            DemoCodeHint(code: challenge!.demoCode!),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          ResendCodeRow(
                            secondsLeft: state.resendSecondsLeft,
                            isResending: state.isResending,
                            onResend: () =>
                                bloc.add(const OtpResendRequested()),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xl),
                        child: Column(
                          children: [
                            const PrivacyNote(),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.otpVerify,
                              isLoading: state.isSubmitting,
                              // Stays non-null while verifying so the button keeps its enabled
                              // look; AppButton ignores taps and the bloc drops duplicates.
                              onPressed: state.canSubmit || state.isSubmitting
                                  ? () => bloc.add(const OtpSubmitted())
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
