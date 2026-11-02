import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_event.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_summary_card.dart';

/// TEMPORARY: replaced by the role-based home shells in a later branch.
class HomePlaceholderPage extends StatelessWidget {
  const HomePlaceholderPage({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phone = context.select<AuthBloc, String>(
      (bloc) => bloc.state.user?.phoneNumber ?? '',
    );
    final isSigningOut = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isSigningOut,
    );
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.failure != current.failure && current.failure != null,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(state.failure!.message))),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.homePlaceholderTitle)),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ProfileSummaryCard(),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  switch (role) {
                    UserRole.rider => l10n.homeSignedInAsRider,
                    UserRole.driver => l10n.homeSignedInAsDriver,
                  },
                  style: context.textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.homePlaceholderSignedInAs(phone),
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: l10n.homePlaceholderSignOut,
                  isLoading: isSigningOut,
                  onPressed: () => context.read<AuthBloc>().add(
                    const AuthSignOutRequested(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (kDebugMode)
                  TextButton(
                    onPressed: () => context.push(Routes.themePreview),
                    child: Text(l10n.homePlaceholderThemePreview),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
