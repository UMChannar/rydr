import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_palette.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/theme/app_text.dart';

abstract final class AppComponentThemes {
  static const BorderRadius _control = BorderRadius.all(
    Radius.circular(AppRadius.control),
  );

  static InputDecorationTheme inputDecoration(
    ColorScheme cs,
    AppColors c,
    TextTheme t,
  ) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: _control,
      borderSide: BorderSide(color: color, width: width),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: cs.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: 18,
      ),
      enabledBorder: border(c.controlBorder, 1.5),
      border: border(c.controlBorder, 1.5),
      focusedBorder: border(cs.primary, 2),
      errorBorder: border(cs.error, 1.5),
      focusedErrorBorder: border(cs.error, 2),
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
      dragHandleSize: const Size(40, 5),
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
      labelStyle: t.labelMedium!
          .copyWith(letterSpacing: 0, color: cs.onSurface)
          .withWeight(FontWeight.w700),
      secondaryLabelStyle: t.labelMedium!
          .copyWith(letterSpacing: 0, color: cs.onPrimary)
          .withWeight(FontWeight.w700),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    );
  }

  static SnackBarThemeData snackBar(ColorScheme cs, AppColors c, TextTheme t) {
    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.strong,
      contentTextStyle: t.bodyMedium!.copyWith(color: c.onStrong),
      actionTextColor: cs.primary,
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
      linearMinHeight: 8,
    );
  }

  static AppBarTheme appBar(ColorScheme cs, AppColors c, TextTheme t) {
    return AppBarTheme(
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
