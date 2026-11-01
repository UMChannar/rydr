import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('lerp at 0 returns light and at 1 returns dark', () {
      final atZero = AppColors.light.lerp(AppColors.dark, 0);
      final atOne = AppColors.light.lerp(AppColors.dark, 1);

      expect(atZero.background, AppColors.light.background);
      expect(atZero.success, AppColors.light.success);
      expect(atZero.mapCar, AppColors.light.mapCar);
      expect(atOne.background, AppColors.dark.background);
      expect(atOne.success, AppColors.dark.success);
      expect(atOne.mapCar, AppColors.dark.mapCar);
    });

    test('lerp at 0.5 interpolates each field', () {
      final mid = AppColors.light.lerp(AppColors.dark, 0.5);

      expect(
        mid.success,
        Color.lerp(AppColors.light.success, AppColors.dark.success, 0.5),
      );
    });

    test('lerp with null returns the same instance', () {
      expect(identical(AppColors.light.lerp(null, 0.5), AppColors.light), true);
    });

    test('copyWith changes only the given field', () {
      const replacement = Color(0xFF123456);
      final copy = AppColors.light.copyWith(success: replacement);

      expect(copy.success, replacement);
      expect(copy.danger, AppColors.light.danger);
      expect(copy.background, AppColors.light.background);
    });

    test('exposes the design token values', () {
      expect(AppColors.light.success, const Color(0xFF17744B));
      expect(AppColors.dark.success, const Color(0xFF5BD18F));
    });
  });
}
