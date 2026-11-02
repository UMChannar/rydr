import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Decorative Cash / Card switch used in the pay slide.
class PaymentMethodPreviewToggle extends StatelessWidget {
  const PaymentMethodPreviewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final options = [
      (Icons.payments_outlined, l10n.paymentMethodCash, true),
      (Icons.credit_card_outlined, l10n.paymentMethodCard, false),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (icon, label, selected) in options)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: selected ? colors.strong : null,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: selected ? colors.onStrong : colors.muted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        label,
                        style: text.bodyMedium?.copyWith(
                          color: selected ? colors.onStrong : colors.muted,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
