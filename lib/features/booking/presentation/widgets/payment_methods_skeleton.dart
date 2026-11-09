import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Two placeholder tiles while the payment methods load.
class PaymentMethodsSkeleton extends StatelessWidget {
  const PaymentMethodsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: context.l10n.paymentMethodsLoadingSemantics,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < 2; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.raised,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const SizedBox(
                  width: double.infinity,
                  height: AppSizes.rideTypeOptionHeight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
