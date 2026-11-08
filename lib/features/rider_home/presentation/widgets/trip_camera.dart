import 'package:flutter/painting.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';

/// Camera moves that respect the part of the map the top controls and the
/// sheet leave free.
abstract final class TripCamera {
  /// Whether the pins moved enough to refit the camera. A pickup that merely
  /// follows GPS does not count, or the map would jump on every fix.
  static bool pinsMoved(BookingState previous, BookingState current) {
    if (previous.dropoff != current.dropoff) return true;
    if (previous.pickupSource != current.pickupSource) return true;
    return current.pickupSource == PickupSource.chosen &&
        previous.pickup != current.pickup;
  }

  /// Padding for the free band: [topOverlay] and [sheetHeight] plus a margin.
  /// When they would leave the route less than its minimum share of
  /// [mapHeight], both shrink in proportion.
  static EdgeInsets padding({
    required double mapHeight,
    required double topOverlay,
    required double sheetHeight,
  }) {
    var top = topOverlay + AppSpacing.sm;
    var bottom = sheetHeight + AppSpacing.md;
    final limit = mapHeight * (1 - AppSizes.fitMinRouteShare);
    if (top + bottom > limit) {
      final scale = limit / (top + bottom);
      top *= scale;
      bottom *= scale;
    }
    return EdgeInsets.fromLTRB(AppSpacing.xxl, top, AppSpacing.xxl, bottom);
  }

  /// Centres [target] in the free band instead of the whole map.
  static void moveIntoView(
    MapController controller,
    EdgeInsets padding,
    Coordinates target,
    double zoom,
  ) => controller.move(
    target.toLatLng(),
    zoom,
    offset: Offset(0, (padding.top - padding.bottom) / 2),
  );

  /// Fits both pins and the route into the free band.
  static void fit(
    MapController controller,
    EdgeInsets padding,
    List<Coordinates> points,
    double maxZoom,
  ) => controller.fitCamera(
    CameraFit.coordinates(
      coordinates: [for (final point in points) point.toLatLng()],
      padding: padding,
      maxZoom: maxZoom,
    ),
  );

  /// Points the camera at what the trip has so far: the anchor or the chosen
  /// pickup before a drop-off, the drop-off alone before a pickup, otherwise
  /// both pins and the route.
  static void follow({
    required MapController controller,
    required EdgeInsets padding,
    required BookingState state,
    required Coordinates anchor,
    required List<Coordinates> routePoints,
    required double idleZoom,
    required double tripZoom,
  }) {
    final dropoff = state.dropoff;
    if (dropoff == null) {
      final chosen = state.pickupSource == PickupSource.chosen
          ? state.pickup?.coordinates
          : null;
      moveIntoView(controller, padding, chosen ?? anchor, idleZoom);
      return;
    }
    final pickup = state.pickup;
    if (pickup == null) {
      moveIntoView(controller, padding, dropoff.coordinates, tripZoom);
      return;
    }
    fit(controller, padding, [
      pickup.coordinates,
      dropoff.coordinates,
      ...routePoints,
    ], tripZoom);
  }
}
