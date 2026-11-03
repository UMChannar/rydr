import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/widgets/where_to_search_field.dart';

/// The bottom sheet with the greeting and the destination search row. Search
/// itself arrives in a later update, so tapping the row says so.
class WhereToSheet extends StatelessWidget {
  const WhereToSheet({super.key, required this.period});

  final GreetingPeriod period;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final name = context.select<UserProfileBloc, String?>(
      (bloc) => bloc.state.profile?.name,
    );
    final words = (name ?? '').trim().split(RegExp(r'\s+'));
    final firstName = words.first;
    final greeting = firstName.isEmpty
        ? l10n.riderHomeGreetingNoName(period.name)
        : l10n.riderHomeGreeting(period.name, firstName);
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.handle,
                    borderRadius: BorderRadius.circular(
                      AppSizes.dragHandle.height,
                    ),
                  ),
                  child: SizedBox.fromSize(size: AppSizes.dragHandle),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                greeting,
                style: context.textTheme.titleSmall?.copyWith(
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.riderHomeWhereTo,
                style: context.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              WhereToSearchField(
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.riderHomeSearchComingSoon)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
