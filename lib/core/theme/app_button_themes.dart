import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/theme/app_text.dart';

abstract final class AppButtonThemes {
  static const Size _minSize = Size(64, AppSizes.buttonHeight);
  static const EdgeInsets _padding = EdgeInsets.symmetric(
    horizontal: AppSpacing.xl,
  );
  static const RoundedRectangleBorder _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(AppRadius.control)),
  );

  static FilledButtonThemeData filled(ColorScheme cs) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 0,
        minimumSize: _minSize,
        padding: _padding,
        shape: _shape,
        textStyle: AppText.textTheme().titleLarge!.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  static OutlinedButtonThemeData outlined(ColorScheme cs, AppColors colors) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: cs.surface,
        foregroundColor: cs.onSurface,
        side: BorderSide(
          color: colors.controlBorder,
          width: AppSizes.borderThin,
        ),
        minimumSize: _minSize,
        padding: _padding,
        shape: _shape,
        textStyle: AppText.textTheme().titleMedium!.copyWith(
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  static TextButtonThemeData text(AppColors colors) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.accent,
        minimumSize: const Size(48, 48),
        textStyle: AppText.textTheme().bodyMedium!.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  static ButtonStyle strong(AppColors c) {
    return FilledButton.styleFrom(
      backgroundColor: c.strong,
      foregroundColor: c.onStrong,
    );
  }
}
