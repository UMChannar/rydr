import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/car_marker_painter.dart';

/// A car on the map, turned to [bearingDegrees] (0 = north, clockwise).
class CarMarker extends StatelessWidget {
  const CarMarker({super.key, required this.bearingDegrees});

  final double bearingDegrees;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ExcludeSemantics(
      child: Center(
        child: Transform.rotate(
          angle: bearingDegrees * math.pi / 180,
          child: CustomPaint(
            size: const Size(
              AppSizes.carMarkerWidth,
              AppSizes.carMarkerHeight,
            ),
            painter: CarMarkerPainter(
              bodyColor: colors.mapCar,
              glassColor: colors.mapCarGlass,
            ),
          ),
        ),
      ),
    );
  }
}
