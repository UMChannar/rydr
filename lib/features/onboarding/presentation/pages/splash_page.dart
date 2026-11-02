import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/app_logo.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_event.dart';

/// Shown while the session and profile load. Never navigates itself: the
/// router guards move the user on once the gate is known.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final failure = context.select<UserProfileBloc, Failure?>(
      (bloc) => bloc.state.failure,
    );
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: failure == null
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 300),
                    builder: (context, opacity, child) =>
                        Opacity(opacity: opacity, child: child),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppLogo(),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          l10n.splashTagline,
                          style: text.bodyMedium?.copyWith(
                            color: context.appColors.muted,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: AppSizes.feedbackIcon,
                        color: context.colorScheme.error,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        failure.message,
                        style: text.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppButton(
                        label: l10n.startupErrorRetry,
                        onPressed: () => context.read<UserProfileBloc>().add(
                          const UserProfileRetryRequested(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        height: AppSizes.buttonHeight,
                        child: BlocSelector<AuthBloc, AuthState, bool>(
                          selector: (state) => state.isSigningOut,
                          builder: (context, isSigningOut) => TextButton(
                            onPressed: isSigningOut
                                ? null
                                : () => context.read<AuthBloc>().add(
                                    const AuthSignOutRequested(),
                                  ),
                            child: Text(l10n.startupErrorSignOut),
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
