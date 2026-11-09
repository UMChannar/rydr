import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_icon.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';

/// One payment method in the picker, styled like a ride option card. Part of
/// a radio group, so only one tile is selected at a time.
class PaymentMethodTile extends StatelessWidget {
  const PaymentMethodTile({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final text = context.textTheme;
    final label = method.label(l10n);
    final detail = switch (method) {
      CashPayment() => l10n.paymentMethodCashDetail,
      CardPayment() => l10n.paymentMethodCardDetail,
    };
    return Semantics(
      container: true,
      label: '$label, $detail',
      inMutuallyExclusiveGroup: true,
      checked: selected,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSizes.rideTypeOptionHeight,
            ),
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: selected ? colors.selectedSurface : scheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: selected ? scheme.primary : colors.outline,
                width: AppSizes.borderFocus,
              ),
            ),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.raised,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.placeTile,
                    child: Icon(
                      method.icon,
                      size: AppSizes.placeIcon,
                      color: colors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: text.titleMedium),
                      Text(
                        detail,
                        style: text.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? scheme.primary : colors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
