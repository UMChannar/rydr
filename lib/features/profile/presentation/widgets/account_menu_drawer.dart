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
import 'package:rydr/features/profile/presentation/widgets/profile_summary_card.dart';

/// The account menu: who is signed in, the entries a home adds, sign out and
/// (in debug) the theme preview.
class AccountMenuDrawer extends StatelessWidget {
  const AccountMenuDrawer({super.key, this.entries = const []});

  /// [AccountMenuEntry] rows shown between the profile and sign out.
  final List<Widget> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSigningOut = context.select<AuthBloc, bool>(
      (bloc) => bloc.state.isSigningOut,
    );
    return Drawer(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ProfileSummaryCard(),
              const SizedBox(height: AppSpacing.xl),
              if (entries.isNotEmpty) ...[
                ...entries,
                const SizedBox(height: AppSpacing.xl),
              ],
              AppButton(
                label: l10n.riderMenuSignOut,
                isLoading: isSigningOut,
                onPressed: () =>
                    context.read<AuthBloc>().add(const AuthSignOutRequested()),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () => context.push(Routes.themePreview),
                  child: Text(l10n.riderMenuThemePreview),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
