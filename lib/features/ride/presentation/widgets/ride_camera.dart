import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';

/// Camera moves for the trip map that keep the action in the part of the map
/// the banner and the sheet leave free.
abstract final class RideCamera {
  /// Padding for the free band: [top] (the banner's bottom edge) and [bottom]
  /// (the sheet's height) plus a margin, and room on the right for the
  /// recenter button. When top and bottom would leave less than the minimum
  /// share of [mapHeight], both shrink in proportion.
  static EdgeInsets padding({
    required double mapHeight,
    required double top,
    required double bottom,
  }) {
    var topPad = top + AppSpacing.sm;
    var bottomPad = bottom + AppSpacing.lg;
    final limit = mapHeight * (1 - AppSizes.fitMinRouteShare);
    if (topPad + bottomPad > limit && topPad + bottomPad > 0) {
      final scale = limit / (topPad + bottomPad);
      topPad *= scale;
      bottomPad *= scale;
    }
    return EdgeInsets.fromLTRB(
      AppSpacing.xxl,
      topPad,
      AppSpacing.lg + AppSizes.mapControl + AppSpacing.sm,
      bottomPad,
    );
  }

  /// Fits [points] into the free band. One point (or several at the same
  /// spot) is centred in the band at [maxZoom] instead.
  static void fit(
    MapController controller,
    List<Coordinates> points,
    EdgeInsets padding,
    double maxZoom,
  ) {
    if (points.isEmpty) return;
    if (points.toSet().length == 1) {
      controller.move(
        points.first.toLatLng(),
        maxZoom,
        offset: Offset(0, (padding.top - padding.bottom) / 2),
      );
      return;
    }
    controller.fitCamera(
      CameraFit.coordinates(
        coordinates: [for (final point in points) point.toLatLng()],
        padding: padding,
        maxZoom: maxZoom,
      ),
    );
  }
}
