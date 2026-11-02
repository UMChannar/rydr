import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A row of [total] segments with the first [current] filled.
class StepProgressBar extends StatelessWidget {
  const StepProgressBar({
    super.key,
    required this.current,
    required this.total,
    required this.semanticsLabel,
    this.activeColor,
  });

  final int current;
  final int total;
  final String semanticsLabel;

  /// Defaults to the strong ink color.
  final Color? activeColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  height: AppSizes.stepBarHeight,
                  decoration: BoxDecoration(
                    color: i < current
                        ? activeColor ?? colors.strong
                        : colors.outline,
                    borderRadius: BorderRadius.circular(
                      AppSizes.stepBarHeight / 2,
                    ),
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
