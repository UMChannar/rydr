import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_theme.dart';

void main() {
  final cases = <(String, ThemeData, Brightness, AppColors)>[
    ('light', AppTheme.light(), Brightness.light, AppColors.light),
    ('dark', AppTheme.dark(), Brightness.dark, AppColors.dark),
  ];

  for (final (name, theme, brightness, colors) in cases) {
    group('AppTheme $name', () {
      test('is a Material 3 theme with the right brightness', () {
        expect(theme.useMaterial3, true);
        expect(theme.brightness, brightness);
      });

      test('uses the brand color scheme', () {
        expect(theme.colorScheme.primary, const Color(0xFFFFB300));
        expect(theme.colorScheme.onPrimary, const Color(0xFF16150F));
        expect(theme.colorScheme.surface, colors.surface);
        expect(theme.scaffoldBackgroundColor, colors.background);
      });

      test('registers the AppColors extension', () {
        expect(theme.extension<AppColors>(), colors);
      });

      test('keeps font variations after applying colors', () {
        expect(theme.textTheme.titleLarge!.fontVariations, isNotEmpty);
      });

      test('themes components', () {
        final filledBg = theme.filledButtonTheme.style!.backgroundColor!
            .resolve(<WidgetState>{});
        expect(filledBg, const Color(0xFFFFB300));

        final shape = theme.bottomSheetTheme.shape! as RoundedRectangleBorder;
        final radius = shape.borderRadius as BorderRadius;
        expect(radius.topLeft, const Radius.circular(28));
      });
    });
  }
}
