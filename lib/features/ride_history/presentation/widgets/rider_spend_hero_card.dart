import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';

/// What the rider spent and how many trips they took in the last 30 days.
class RiderSpendHeroCard extends StatelessWidget {
  const RiderSpendHeroCard({
    super.key,
    required this.spent,
    required this.trips,
  });

  /// In minor units.
  final int spent;
  final int trips;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.strong,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.riderDashboardLast30Days,
                style: text.labelLarge?.copyWith(color: colors.onStrong),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.money(spent),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.displaySmall?.copyWith(
                  color: colors.onStrongAccent,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.riderDashboardTripCount(trips),
                style: text.titleSmall?.copyWith(color: colors.onStrong),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.riderDashboardSpendNote,
                style: text.bodySmall?.copyWith(color: colors.onStrong),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
