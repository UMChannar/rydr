import 'package:flutter/material.dart';

abstract final class AppText {
  static const String fontFamily = 'Manrope';

  static TextStyle _style(
    double size,
    FontWeight weight, {
    double? letterSpacing,
    double? height,
  }) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  static TextTheme textTheme() {
    return TextTheme(
      displayLarge: _style(40, FontWeight.w800, letterSpacing: -1.6, height: 1),
      displayMedium: _style(36, FontWeight.w800, letterSpacing: -1.26),
      displaySmall: _style(34, FontWeight.w800, letterSpacing: -1.19),
      headlineLarge: _style(
        32,
        FontWeight.w800,
        letterSpacing: -1.12,
        height: 1.1,
      ),
      headlineMedium: _style(26, FontWeight.w800, letterSpacing: -0.78),
      headlineSmall: _style(22, FontWeight.w800, letterSpacing: -0.66),
      titleLarge: _style(17, FontWeight.w700),
      titleMedium: _style(16, FontWeight.w700),
      titleSmall: _style(14, FontWeight.w700),
      bodyLarge: _style(16, FontWeight.w500, height: 1.5),
      bodyMedium: _style(15, FontWeight.w500),
      bodySmall: _style(13, FontWeight.w500),
      labelLarge: _style(15, FontWeight.w800),
      labelMedium: _style(12, FontWeight.w800, letterSpacing: 0.96),
      labelSmall: _style(11, FontWeight.w700, letterSpacing: 0.44),
    );
  }
}

extension TextStyleWeight on TextStyle {
  /// Returns a copy with [w] applied to both `fontWeight` and the `wght`
  /// font variation, which Flutter does not keep in sync for variable fonts.
  TextStyle withWeight(FontWeight w) {
    return copyWith(
      fontWeight: w,
      fontVariations: [FontVariation.weight(w.value.toDouble())],
    );
  }
}
