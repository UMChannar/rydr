import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_colors.dart';

const _marker = Color(0xFF123456);

final _getters = <(String, Color Function(AppColors))>[
  ('background', (c) => c.background),
  ('surface', (c) => c.surface),
  ('ink', (c) => c.ink),
  ('muted', (c) => c.muted),
  ('outline', (c) => c.outline),
  ('outlineStrong', (c) => c.outlineStrong),
  ('controlBorder', (c) => c.controlBorder),
  ('handle', (c) => c.handle),
  ('raised', (c) => c.raised),
  ('selectedSurface', (c) => c.selectedSurface),
  ('accent', (c) => c.accent),
  ('accentContainer', (c) => c.accentContainer),
  ('strong', (c) => c.strong),
  ('onStrong', (c) => c.onStrong),
  ('onStrongAccent', (c) => c.onStrongAccent),
  ('success', (c) => c.success),
  ('successContainer', (c) => c.successContainer),
  ('danger', (c) => c.danger),
  ('onDanger', (c) => c.onDanger),
  ('location', (c) => c.location),
  ('locationContainer', (c) => c.locationContainer),
  ('onLocationContainer', (c) => c.onLocationContainer),
  ('mapCanvas', (c) => c.mapCanvas),
  ('mapRoute', (c) => c.mapRoute),
  ('mapRouteCasing', (c) => c.mapRouteCasing),
  ('mapRouteTravelled', (c) => c.mapRouteTravelled),
  ('mapCar', (c) => c.mapCar),
  ('mapCarGlass', (c) => c.mapCarGlass),
];

final _overrides = <(String, AppColors Function(AppColors))>[
  ('background', (c) => c.copyWith(background: _marker)),
  ('surface', (c) => c.copyWith(surface: _marker)),
  ('ink', (c) => c.copyWith(ink: _marker)),
  ('muted', (c) => c.copyWith(muted: _marker)),
  ('outline', (c) => c.copyWith(outline: _marker)),
  ('outlineStrong', (c) => c.copyWith(outlineStrong: _marker)),
  ('controlBorder', (c) => c.copyWith(controlBorder: _marker)),
  ('handle', (c) => c.copyWith(handle: _marker)),
  ('raised', (c) => c.copyWith(raised: _marker)),
  ('selectedSurface', (c) => c.copyWith(selectedSurface: _marker)),
  ('accent', (c) => c.copyWith(accent: _marker)),
  ('accentContainer', (c) => c.copyWith(accentContainer: _marker)),
  ('strong', (c) => c.copyWith(strong: _marker)),
  ('onStrong', (c) => c.copyWith(onStrong: _marker)),
  ('onStrongAccent', (c) => c.copyWith(onStrongAccent: _marker)),
  ('success', (c) => c.copyWith(success: _marker)),
  ('successContainer', (c) => c.copyWith(successContainer: _marker)),
  ('danger', (c) => c.copyWith(danger: _marker)),
  ('onDanger', (c) => c.copyWith(onDanger: _marker)),
  ('location', (c) => c.copyWith(location: _marker)),
  ('locationContainer', (c) => c.copyWith(locationContainer: _marker)),
  ('onLocationContainer', (c) => c.copyWith(onLocationContainer: _marker)),
  ('mapCanvas', (c) => c.copyWith(mapCanvas: _marker)),
  ('mapRoute', (c) => c.copyWith(mapRoute: _marker)),
  ('mapRouteCasing', (c) => c.copyWith(mapRouteCasing: _marker)),
  ('mapRouteTravelled', (c) => c.copyWith(mapRouteTravelled: _marker)),
  ('mapCar', (c) => c.copyWith(mapCar: _marker)),
  ('mapCarGlass', (c) => c.copyWith(mapCarGlass: _marker)),
];

void main() {
  group('AppColors', () {
    test('getter and override lists cover every field', () {
      expect(_getters.length, 28);
      expect(_overrides.length, _getters.length);
    });

    test('lerp at 0 returns light and at 1 returns dark for every field', () {
      final atZero = AppColors.light.lerp(AppColors.dark, 0);
      final atOne = AppColors.light.lerp(AppColors.dark, 1);

      for (final (name, get) in _getters) {
        expect(get(atZero), get(AppColors.light), reason: name);
        expect(get(atOne), get(AppColors.dark), reason: name);
      }
    });

    test('lerp at 0.5 interpolates every field', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5);

      for (final (name, get) in _getters) {
        expect(
          get(mid),
          Color.lerp(get(AppColors.light), get(AppColors.dark), 0.5),
          reason: name,
        );
      }
    });

    test('lerp with null returns the same instance', () {
      expect(identical(AppColors.light.lerp(null, 0.5), AppColors.light), true);
    });

    test('copyWith without arguments equals the original per field', () {
      final copy = AppColors.light.copyWith();

      for (final (name, get) in _getters) {
        expect(get(copy), get(AppColors.light), reason: name);
      }
    });

    test('copyWith overrides exactly one field', () {
      for (var i = 0; i < _overrides.length; i++) {
        final copy = _overrides[i].$2(AppColors.light);

        for (var j = 0; j < _getters.length; j++) {
          final (name, get) = _getters[j];
          if (i == j) {
            expect(get(copy), _marker, reason: name);
          } else {
            expect(get(copy), get(AppColors.light), reason: name);
          }
        }
      }
    });

    test('exposes the design token values', () {
      expect(AppColors.light.success, const Color(0xFF17744B));
      expect(AppColors.dark.success, const Color(0xFF5BD18F));
      expect(AppColors.light.onStrongAccent, const Color(0xFFFFB300));
      expect(AppColors.dark.onStrongAccent, const Color(0xFF8A5A00));
    });
  });
}
