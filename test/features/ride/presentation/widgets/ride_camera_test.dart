import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_camera.dart';

void main() {
  test('padding adds a margin to the covered edges', () {
    final padding = RideCamera.padding(mapHeight: 1000, top: 80, bottom: 200);

    expect(padding.top, 80 + AppSpacing.sm);
    expect(padding.bottom, 200 + AppSpacing.md);
    expect(padding.left, AppSpacing.xxl);
  });

  test('padding shrinks both edges to keep room for the route', () {
    final padding = RideCamera.padding(mapHeight: 500, top: 200, bottom: 400);

    expect(padding.top + padding.bottom, closeTo(500 * 0.6, 0.001));
    expect(padding.bottom / padding.top, closeTo(412 / 208, 0.001));
  });
}
