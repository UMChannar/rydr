import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    super.key,
    this.digit,
    this.isActive = false,
    this.hasError = false,
  });

  final String? digit;
  final bool isActive;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final borderColor = hasError
        ? scheme.error
        : isActive
        ? scheme.primary
        : colors.controlBorder;
    return Container(
      height: AppSizes.inputHeight,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isActive ? colors.selectedSurface : scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: borderColor,
          width: isActive ? AppSizes.borderFocus : AppSizes.borderThin,
        ),
      ),
      child: digit != null
          ? FittedBox(
              child: Text(digit!, style: context.textTheme.headlineMedium),
            )
          : isActive
          ? SizedBox(
              width: AppSizes.borderFocus,
              height: AppSizes.caretHeight,
              child: ColoredBox(color: colors.ink),
            )
          : null,
    );
  }
}
