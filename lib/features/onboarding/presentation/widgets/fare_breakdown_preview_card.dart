import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Decorative fare breakdown with a promo applied, used in the pay slide.
class FareBreakdownPreviewCard extends StatelessWidget {
  const FareBreakdownPreviewCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final lines = [
      (
        l10n.onboardingPreviewBaseDistance,
        l10n.onboardingPreviewBaseDistanceAmount,
        false,
      ),
      (l10n.onboardingPreviewTime, l10n.onboardingPreviewTimeAmount, false),
      (
        l10n.onboardingPreviewPromoCode,
        l10n.onboardingPreviewPromoAmount,
        true,
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    l10n.onboardingPreviewTripFare.toUpperCase(),
                    style: text.labelMedium?.copyWith(color: colors.muted),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.successContainer,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      l10n.onboardingPreviewPromoApplied,
                      style: text.bodySmall?.copyWith(
                        color: colors.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            for (final (label, amount, isPromo) in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(color: colors.muted),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      amount,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isPromo ? colors.success : null,
                      ),
                    ),
                  ],
                ),
              ),
            Divider(color: colors.outline),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(l10n.onboardingPreviewTotal, style: text.labelLarge),
                Text(
                  l10n.onboardingPreviewTotalAmount,
                  style: text.headlineMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
