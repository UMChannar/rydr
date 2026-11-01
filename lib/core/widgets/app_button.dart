import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Full-width primary button. While [isLoading] it keeps its enabled look but
/// ignores taps and shows a spinner. A null [onPressed] disables it.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.trailingIcon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final onPrimary = context.colorScheme.onPrimary;
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: IgnorePointer(
        ignoring: isLoading,
        child: FilledButton(
          onPressed: onPressed,
          child: isLoading
              ? Semantics(
                  label: context.l10n.buttonLoadingSemantics,
                  child: SizedBox.square(
                    dimension: AppSizes.buttonSpinner,
                    child: CircularProgressIndicator(
                      strokeWidth: AppSizes.borderFocus,
                      color: onPrimary,
                    ),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(label, overflow: TextOverflow.ellipsis),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Icon(trailingIcon),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
