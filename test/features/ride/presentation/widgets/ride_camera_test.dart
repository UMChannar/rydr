import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_camera.dart';

void main() {
  test('padding adds a margin to the covered edges', () {
    final padding = RideCamera.padding(mapHeight: 1000, top: 80, bottom: 200);

    expect(padding.top, 80 + AppSpacing.sm + LocationPin.height);
    expect(
      padding.bottom,
      200 + AppSpacing.lg + AppSizes.carMarkerHitBox / 2,
    );
  });

  test('padding leaves room for the drawn markers, not just their points', () {
    final padding = RideCamera.padding(mapHeight: 1000, top: 80, bottom: 200);
    final side = max(LocationPin.width, AppSizes.carMarkerHitBox) / 2;

    expect(padding.top - 80 - AppSpacing.sm, LocationPin.height);
    expect(padding.left, AppSpacing.xxl + side);
    expect(
      padding.right,
      AppSpacing.lg + AppSizes.mapControl + AppSpacing.sm + side,
    );
    expect(
      padding.bottom - 200 - AppSpacing.lg,
      AppSizes.carMarkerHitBox / 2,
    );
  });

  test('padding keeps the right edge clear of the recenter button', () {
    final padding = RideCamera.padding(mapHeight: 1000, top: 80, bottom: 200);

    expect(
      padding.right,
      greaterThanOrEqualTo(AppSpacing.lg + AppSizes.mapControl),
    );
  });

  test('padding shrinks both edges to keep room for the route', () {
    final padding = RideCamera.padding(mapHeight: 500, top: 200, bottom: 400);

    final top = padding.top - LocationPin.height;
    final bottom = padding.bottom - AppSizes.carMarkerHitBox / 2;
    expect(top + bottom, closeTo(500 * 0.6, 0.001));
    expect(bottom / top, closeTo(416 / 208, 0.001));
  });
}
