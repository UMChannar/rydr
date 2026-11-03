import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';

/// A top-down car pointing up: body with a windscreen near the nose.
class CarMarkerPainter extends CustomPainter {
  const CarMarkerPainter({required this.bodyColor, required this.glassColor});

  final Color bodyColor;
  final Color glassColor;

  @override
  void paint(Canvas canvas, Size size) {
    final body = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppSizes.carBodyRadius),
    );
    final glass = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        (size.width - AppSizes.carGlassWidth) / 2,
        AppSizes.carGlassTop,
        AppSizes.carGlassWidth,
        AppSizes.carGlassHeight,
      ),
      const Radius.circular(AppSizes.carGlassRadius),
    );
    canvas
      ..drawRRect(body, Paint()..color = bodyColor)
      ..drawRRect(glass, Paint()..color = glassColor);
  }

  @override
  bool shouldRepaint(CarMarkerPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.glassColor != glassColor;
}
