import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';

/// Draws a stylised street grid with a route, for the track slide. Colors are
/// passed in so the painter itself holds no palette.
class MockMapPainter extends CustomPainter {
  const MockMapPainter({
    required this.roadColor,
    required this.routeColor,
    required this.routeCasingColor,
  });

  final Color roadColor;
  final Color routeColor;
  final Color routeCasingColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final road = Paint()
      ..color = roadColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.previewRoadStroke * 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(0, h * 0.2), Offset(w, h * 0.2), road)
      ..drawLine(Offset(0, h * 0.62), Offset(w, h * 0.62), road)
      ..drawLine(Offset(w * 0.2, 0), Offset(w * 0.2, h), road)
      ..drawLine(Offset(w * 0.78, 0), Offset(w * 0.78, h), road)
      ..drawLine(Offset(0, h * 0.95), Offset(w, h * 0.1), road);

    final route = Path()
      ..moveTo(w * 0.2, h * 0.9)
      ..lineTo(w * 0.2, h * 0.62)
      ..cubicTo(w * 0.2, h * 0.5, w * 0.35, h * 0.4, w * 0.5, h * 0.4)
      ..lineTo(w * 0.7, h * 0.4);
    canvas
      ..drawPath(
        route,
        Paint()
          ..color = routeCasingColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.previewRouteStroke * 2
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        route,
        Paint()
          ..color = routeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.previewRouteStroke
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(MockMapPainter oldDelegate) =>
      oldDelegate.roadColor != roadColor ||
      oldDelegate.routeColor != routeColor ||
      oldDelegate.routeCasingColor != routeCasingColor;
}
