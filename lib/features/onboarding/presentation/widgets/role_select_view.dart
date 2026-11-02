import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/step_progress_bar.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_state.dart';
import 'package:rydr/features/onboarding/presentation/widgets/role_option_card.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

class RoleSelectView extends StatelessWidget {
  const RoleSelectView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final cubit = context.read<RoleSelectCubit>();
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpacing.xl * 2,
              ),
              child: BlocBuilder<RoleSelectCubit, RoleSelectState>(
                builder: (context, state) => Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StepProgressBar(
                          current: 2,
                          total: 3,
                          semanticsLabel: l10n.roleSelectStepSemantics(2, 3),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Text(l10n.roleSelectTitle, style: text.headlineLarge),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          l10n.roleSelectSubtitle,
                          style: text.bodyLarge?.copyWith(
                            color: context.appColors.muted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        RoleOptionCard(
                          icon: Icons.place_outlined,
                          title: l10n.roleRiderTitle,
                          body: l10n.roleRiderBody,
                          selected: state.selected == UserRole.rider,
                          onTap: () => cubit.roleSelected(UserRole.rider),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        RoleOptionCard(
                          icon: Icons.drive_eta_outlined,
                          title: l10n.roleDriverTitle,
                          body: l10n.roleDriverBody,
                          selected: state.selected == UserRole.driver,
                          onTap: () => cubit.roleSelected(UserRole.driver),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.xl),
                      child: AppButton(
                        label: state.selected == UserRole.rider
                            ? l10n.roleContinueAsRider
                            : l10n.roleContinueAsDriver,
                        isLoading: state.isBusy,
                        onPressed: () {
                          final uid = context.read<UserProfileBloc>().state.uid;
                          if (uid != null) cubit.submitted(uid: uid);
                        },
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
