import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_button_themes.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_component_themes.dart';
import 'package:rydr/core/theme/app_palette.dart';
import 'package:rydr/core/theme/app_text.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors c) {
    final isDark = brightness == Brightness.dark;
    final cs =
        ColorScheme.fromSeed(
          seedColor: AppPalette.primary,
          brightness: brightness,
          dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        ).copyWith(
          primary: AppPalette.primary,
          onPrimary: AppPalette.ink,
          primaryContainer: c.accentContainer,
          onPrimaryContainer: AppPalette.lightAccent,
          surface: c.surface,
          onSurface: c.ink,
          onSurfaceVariant: c.muted,
          outline: c.outline,
          outlineVariant: isDark
              ? AppPalette.darkOutline
              : AppPalette.lightOutlineVariant,
          surfaceContainer: c.raised,
          surfaceContainerHigh: isDark
              ? AppPalette.darkOutline
              : AppPalette.lightSurfaceContainerHigh,
          surfaceContainerHighest: c.handle,
          error: isDark
              ? AppPalette.darkDangerText
              : AppPalette.lightDangerText,
          errorContainer: isDark ? null : AppPalette.lightDangerContainer,
          shadow: AppPalette.ink,
          surfaceTint: AppPalette.transparent,
        );
    final text = AppText.textTheme().apply(
      bodyColor: cs.onSurface,
      displayColor: cs.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: cs,
      fontFamily: AppText.fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: c.background,
      extensions: [c],
      filledButtonTheme: AppButtonThemes.filled(cs, c),
      outlinedButtonTheme: AppButtonThemes.outlined(cs, c),
      textButtonTheme: AppButtonThemes.text(cs, c),
      inputDecorationTheme: AppComponentThemes.inputDecoration(cs, c, text),
      bottomSheetTheme: AppComponentThemes.bottomSheet(cs, c),
      cardTheme: AppComponentThemes.card(cs),
      chipTheme: AppComponentThemes.chip(cs, c, text),
      snackBarTheme: AppComponentThemes.snackBar(cs, c, text),
      switchTheme: AppComponentThemes.switchTheme(cs, c),
      progressIndicatorTheme: AppComponentThemes.progressIndicator(cs),
      appBarTheme: AppComponentThemes.appBar(cs, c, text),
      dividerTheme: AppComponentThemes.divider(c),
      listTileTheme: AppComponentThemes.listTile(cs, c, text),
    );
  }
}
