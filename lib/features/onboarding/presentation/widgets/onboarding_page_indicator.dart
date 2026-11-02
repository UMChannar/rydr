import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Dots with the current one stretched into a pill.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    super.key,
    required this.current,
    required this.count,
  });

  final int current;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      label: context.l10n.onboardingSlideSemantics(current + 1, count),
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < count; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                width: i == current
                    ? AppSizes.indicatorPill
                    : AppSizes.indicatorDot,
                height: AppSizes.indicatorDot,
                decoration: BoxDecoration(
                  color: i == current ? colors.strong : colors.handle,
                  borderRadius: BorderRadius.circular(
                    AppSizes.indicatorDot / 2,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
