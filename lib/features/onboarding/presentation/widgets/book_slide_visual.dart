import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/onboarding/presentation/widgets/ride_option_preview_row.dart';

/// Illustration for the "book" slide: a search field above ride type rows.
class BookSlideVisual extends StatelessWidget {
  const BookSlideVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = context.colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sheet),
      child: ColoredBox(
        color: colors.strong,
        child: Stack(
          children: [
            Positioned(
              top: -AppSizes.previewDecorSmall / 2,
              right: -AppSizes.previewDecorSmall / 2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: AppOpacity.tintSoft),
                ),
                child: const SizedBox.square(
                  dimension: AppSizes.previewDecorLarge,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.onStrong.withValues(
                        alpha: AppOpacity.tintMedium,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: SizedBox(
                      height: AppSizes.buttonHeight,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, color: colors.onStrongAccent),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                l10n.onboardingPreviewDestination,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: colors.onStrong,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RideOptionPreviewRow(
                    icon: Icons.two_wheeler,
                    label: l10n.rideTypeBike,
                    fare: l10n.onboardingPreviewFareBike,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RideOptionPreviewRow(
                    icon: Icons.local_taxi_outlined,
                    label: l10n.rideTypeEconomy,
                    subtitle: l10n.onboardingPreviewEconomyEta,
                    fare: l10n.onboardingPreviewFareEconomy,
                    highlighted: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  RideOptionPreviewRow(
                    icon: Icons.directions_car_outlined,
                    label: l10n.rideTypeComfort,
                    fare: l10n.onboardingPreviewFareComfort,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
