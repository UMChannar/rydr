import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/onboarding/presentation/widgets/driver_eta_preview_card.dart';
import 'package:rydr/features/onboarding/presentation/widgets/mock_map_painter.dart';

/// Illustration for the "track" slide: a stylised map with an ETA card.
class TrackSlideVisual extends StatelessWidget {
  const TrackSlideVisual({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sheet),
      child: ColoredBox(
        color: colors.mapCanvas,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: MockMapPainter(
                  roadColor: colors.mapRouteTravelled,
                  routeColor: colors.mapRoute,
                  routeCasingColor: colors.mapRouteCasing,
                ),
              ),
            ),
            const Positioned(
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              bottom: AppSpacing.lg,
              child: DriverEtaPreviewCard(),
            ),
          ],
        ),
      ),
    );
  }
}
