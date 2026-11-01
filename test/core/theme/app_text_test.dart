import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_text.dart';

void main() {
  group('AppText', () {
    final theme = AppText.textTheme();
    final styles = [
      theme.displayLarge,
      theme.displayMedium,
      theme.displaySmall,
      theme.headlineLarge,
      theme.headlineMedium,
      theme.headlineSmall,
      theme.titleLarge,
      theme.titleMedium,
      theme.titleSmall,
      theme.bodyLarge,
      theme.bodyMedium,
      theme.bodySmall,
      theme.labelLarge,
      theme.labelMedium,
      theme.labelSmall,
    ];

    test('every style uses Manrope with a matching wght variation', () {
      for (final style in styles) {
        expect(style, isNotNull);
        expect(style!.fontFamily, 'Manrope');
        expect(style.fontVariations, [
          FontVariation.weight(style.fontWeight!.value.toDouble()),
        ]);
      }
    });

    test('displaySmall is 34 at weight 800', () {
      expect(theme.displaySmall!.fontSize, 34);
      expect(theme.displaySmall!.fontWeight, FontWeight.w800);
    });

    test('labelMedium has positive letter spacing', () {
      expect(theme.labelMedium!.letterSpacing, greaterThan(0));
    });

    test('withWeight updates fontWeight and the wght variation', () {
      final style = theme.bodyMedium!.withWeight(FontWeight.w700);

      expect(style.fontWeight, FontWeight.w700);
      expect(style.fontVariations, const [FontVariation.weight(700)]);
    });
  });
}
