import 'package:flutter/material.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The emergency button on the trip banner. It only dials, and the number is
/// in its tooltip so the rider knows who they are about to call.
class SosButton extends StatelessWidget {
  const SosButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final hint = l10n.rideSosTooltip(AppConstants.emergencyNumber);
    return Tooltip(
      message: hint,
      child: Semantics(
        container: true,
        button: true,
        label: hint,
        child: ExcludeSemantics(
          child: Material(
            color: colors.danger,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.tapTarget,
                  minWidth: AppSizes.tapTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l10n.rideSos,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: colors.onDanger,
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
