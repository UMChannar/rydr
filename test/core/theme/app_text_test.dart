import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_text.dart';

void main() {
  group('AppText', () {
    final theme = AppText.textTheme();
    final styles = {
      'displayLarge': (theme.displayLarge, 40.0, FontWeight.w800),
      'displayMedium': (theme.displayMedium, 36.0, FontWeight.w800),
      'displaySmall': (theme.displaySmall, 34.0, FontWeight.w800),
      'headlineLarge': (theme.headlineLarge, 32.0, FontWeight.w800),
      'headlineMedium': (theme.headlineMedium, 26.0, FontWeight.w800),
      'headlineSmall': (theme.headlineSmall, 22.0, FontWeight.w800),
      'titleLarge': (theme.titleLarge, 17.0, FontWeight.w700),
      'titleMedium': (theme.titleMedium, 16.0, FontWeight.w700),
      'titleSmall': (theme.titleSmall, 14.0, FontWeight.w700),
      'bodyLarge': (theme.bodyLarge, 16.0, FontWeight.w500),
      'bodyMedium': (theme.bodyMedium, 15.0, FontWeight.w500),
      'bodySmall': (theme.bodySmall, 13.0, FontWeight.w500),
      'labelLarge': (theme.labelLarge, 15.0, FontWeight.w800),
      'labelMedium': (theme.labelMedium, 12.0, FontWeight.w800),
      'labelSmall': (theme.labelSmall, 11.0, FontWeight.w700),
    };

    test('every style uses Manrope with the expected size and weight', () {
      styles.forEach((name, spec) {
        final (style, size, weight) = spec;
        expect(style!.fontFamily, 'Manrope', reason: name);
        expect(style.fontSize, size, reason: name);
        expect(style.fontWeight, weight, reason: name);
      });
    });

    test('no style sets fontVariations (fontWeight alone drives wght)', () {
      styles.forEach((name, spec) {
        expect(spec.$1!.fontVariations, isNull, reason: name);
      });
    });

    test('labelMedium has positive letter spacing', () {
      expect(theme.labelMedium!.letterSpacing, greaterThan(0));
    });
  });
}
