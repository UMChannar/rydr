import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_palette.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';

abstract final class AppComponentThemes {
  static const BorderRadius _control = BorderRadius.all(
    Radius.circular(AppRadius.control),
  );

  static InputDecorationThemeData inputDecoration(
    ColorScheme cs,
    AppColors c,
    TextTheme t,
  ) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: _control,
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationThemeData(
      filled: true,
      fillColor: cs.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSizes.inputContentVertical,
      ),
      enabledBorder: border(c.controlBorder, AppSizes.borderThin),
      border: border(c.controlBorder, AppSizes.borderThin),
      focusedBorder: border(cs.primary, AppSizes.borderFocus),
      errorBorder: border(cs.error, AppSizes.borderThin),
      focusedErrorBorder: border(cs.error, AppSizes.borderFocus),
      hintStyle: t.bodyLarge!.copyWith(color: c.muted),
      errorStyle: t.bodySmall!.copyWith(color: cs.error),
    );
  }

  static BottomSheetThemeData bottomSheet(ColorScheme cs, AppColors c) {
    final isDark = cs.brightness == Brightness.dark;
    return BottomSheetThemeData(
      backgroundColor: cs.surface,
      surfaceTintColor: AppPalette.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.sheetTop,
        side: isDark ? BorderSide(color: c.outline) : BorderSide.none,
      ),
      showDragHandle: true,
      dragHandleColor: c.handle,
      dragHandleSize: AppSizes.dragHandle,
    );
  }

  static CardThemeData card(ColorScheme cs) {
    return CardThemeData(
      color: cs.surface,
      surfaceTintColor: AppPalette.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: _control,
        side: BorderSide(color: cs.outlineVariant),
      ),
    );
  }

  static ChipThemeData chip(ColorScheme cs, AppColors c, TextTheme t) {
    return ChipThemeData(
      shape: const StadiumBorder(),
      backgroundColor: c.raised,
      selectedColor: cs.primary,
      labelStyle: t.labelMedium!.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? cs.onPrimary
              : cs.onSurface,
        ),
      ),
      checkmarkColor: cs.onPrimary,
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.chipHorizontal,
        vertical: AppSizes.chipVertical,
      ),
    );
  }

  static SnackBarThemeData snackBar(ColorScheme cs, AppColors c, TextTheme t) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.strong,
      contentTextStyle: t.bodyMedium!.copyWith(color: c.onStrong),
      actionTextColor: c.onStrongAccent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
      ),
      elevation: 0,
    );
  }

  static SwitchThemeData switchTheme(ColorScheme cs, AppColors c) {
    return SwitchThemeData(
      thumbColor: const WidgetStatePropertyAll(AppPalette.white),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? cs.primary : c.handle,
      ),
      trackOutlineColor: const WidgetStatePropertyAll(AppPalette.transparent),
    );
  }

  static ProgressIndicatorThemeData progressIndicator(ColorScheme cs) {
    return ProgressIndicatorThemeData(
      color: cs.primary,
      linearTrackColor: cs.surfaceContainerHigh,
      linearMinHeight: AppSizes.progressHeight,
    );
  }

  static AppBarThemeData appBar(ColorScheme cs, AppColors c, TextTheme t) {
    return AppBarThemeData(
      backgroundColor: c.background,
      foregroundColor: cs.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: AppPalette.transparent,
      centerTitle: false,
      titleTextStyle: t.titleLarge!.copyWith(color: cs.onSurface),
      systemOverlayStyle: cs.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    );
  }

  static DividerThemeData divider(AppColors c) {
    return DividerThemeData(color: c.outline, thickness: 1, space: 1);
  }

  static ListTileThemeData listTile(ColorScheme cs, AppColors c, TextTheme t) {
    return ListTileThemeData(
      titleTextStyle: t.titleMedium!.copyWith(color: cs.onSurface),
      subtitleTextStyle: t.bodySmall!.copyWith(color: c.muted),
      iconColor: cs.onSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      minVerticalPadding: AppSpacing.md,
    );
  }
}
