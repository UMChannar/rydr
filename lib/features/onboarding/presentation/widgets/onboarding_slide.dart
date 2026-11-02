import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One onboarding page. The [visual] is decorative: it is laid out on a fixed
/// canvas and scaled down to fit, and hidden from screen readers.
class OnboardingSlide extends StatelessWidget {
  const OnboardingSlide({
    super.key,
    required this.visual,
    required this.title,
    required this.body,
  });

  final Widget visual;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 3,
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: AppSizes.onboardingVisualWidth,
                height: AppSizes.onboardingVisualHeight,
                // Decorative and laid out on a fixed canvas, so it ignores the
                // user's text scale.
                child: MediaQuery.withNoTextScaling(child: visual),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Flexible(
          flex: 2,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.displaySmall),
                const SizedBox(height: AppSpacing.md),
                Text(
                  body,
                  style: text.bodyLarge?.copyWith(
                    color: context.appColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
