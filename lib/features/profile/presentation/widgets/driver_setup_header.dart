import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/step_progress_bar.dart';

/// "Driver setup · Step N of 2" with a two-segment progress bar and, when
/// [onBack] is set, a back button.
class DriverSetupHeader extends StatelessWidget {
  const DriverSetupHeader({super.key, required this.step, this.onBack});

  static const _total = 2;

  /// 1-based.
  final int step;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final onBack = this.onBack;
    return Row(
      children: [
        if (onBack != null) ...[
          Tooltip(
            message: l10n.driverSetupBack,
            child: Semantics(
              button: true,
              label: l10n.driverSetupBack,
              onTap: onBack,
              child: ExcludeSemantics(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onBack,
                  child: Container(
                    width: AppSizes.backButton,
                    height: AppSizes.backButton,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colorScheme.surface,
                      border: Border.all(color: colors.outline),
                    ),
                    child: Icon(Icons.arrow_back, color: colors.ink),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.driverSetupStepLabel(step, _total),
                style: context.textTheme.labelMedium?.copyWith(
                  color: colors.muted,
                ),
              ),
              const SizedBox(height: AppSizes.stepLabelGap),
              StepProgressBar(
                current: step,
                total: _total,
                semanticsLabel: l10n.profileSetupStepSemantics(step, _total),
                activeColor: context.colorScheme.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
