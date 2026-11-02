import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/onboarding/presentation/widgets/fare_breakdown_preview_card.dart';
import 'package:rydr/features/onboarding/presentation/widgets/payment_method_preview_toggle.dart';

/// Illustration for the "pay" slide: a fare breakdown and a payment toggle.
class PaySlideVisual extends StatelessWidget {
  const PaySlideVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sheet),
      child: ColoredBox(
        color: scheme.primaryContainer,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: -AppSizes.previewDecorSmall / 2,
              bottom: -AppSizes.previewDecorSmall / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(
                    alpha: AppOpacity.tintStrong,
                  ),
                ),
                child: const SizedBox.square(
                  dimension: AppSizes.previewDecorLarge,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FareBreakdownPreviewCard(),
                  SizedBox(height: AppSpacing.lg),
                  PaymentMethodPreviewToggle(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
