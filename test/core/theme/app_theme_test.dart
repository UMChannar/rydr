import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_colors.dart';
import 'package:rydr/core/theme/app_theme.dart';

void _noop(bool _) {}

double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrastRatio(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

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

      test('does not set font variations on text styles', () {
        expect(theme.textTheme.titleLarge!.fontVariations, isNull);
      });

      test('meets WCAG AA 4.5:1 for text pairs', () {
        final cs = theme.colorScheme;
        final surface = cs.surface;
        final pairs = <(String, Color, Color)>[
          ('onSurface on surface', cs.onSurface, surface),
          ('onSurface on background', cs.onSurface, colors.background),
          ('muted on surface', colors.muted, surface),
          ('muted on background', colors.muted, colors.background),
          ('selected chip label on primary', cs.onPrimary, cs.primary),
          ('snackbar content on strong', colors.onStrong, colors.strong),
          ('snackbar action on strong', colors.onStrongAccent, colors.strong),
          (
            'onPrimaryContainer on primaryContainer',
            cs.onPrimaryContainer,
            Color.alphaBlend(cs.primaryContainer, surface),
          ),
          ('onPrimary on primary', cs.onPrimary, cs.primary),
        ];

        for (final (label, fg, bg) in pairs) {
          expect(
            contrastRatio(fg, bg),
            greaterThanOrEqualTo(4.5),
            reason: label,
          );
        }
      });

      testWidgets('selected FilterChip label uses onPrimary', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: const Scaffold(
              body: FilterChip(
                label: Text('Chip'),
                selected: true,
                onSelected: _noop,
              ),
            ),
          ),
        );

        final style = tester
            .widget<RichText>(
              find.descendant(
                of: find.byType(FilterChip),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!;
        expect(style.color, theme.colorScheme.onPrimary);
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
