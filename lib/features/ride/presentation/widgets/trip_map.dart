import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/car_marker.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/core/widgets/location_pin_kind.dart';
import 'package:rydr/core/widgets/map_attribution.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/core/widgets/map_tile_layer.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_camera.dart';

/// The map of an active trip: the route, the approach, the pins and the
/// assigned car. It takes plain values, so it works under any bloc. The camera
/// refits only when [fitKey] changes (and once the map is ready) or on the
/// recenter button, so it never fights the rider's own panning. Rotation is
/// off, so a bearing is also the car's angle on screen.
class TripMap extends StatefulWidget {
  const TripMap({
    super.key,
    this.route,
    this.approach,
    required this.pickup,
    this.dropoff,
    this.carPosition,
    this.carBearing = 0,
    required this.fitKey,
    this.fitRoute = false,
    required this.bottomInset,
    this.topInset = 0,
    this.tileProvider,
  });

  /// The trip's route, drawn under the pins; null or short draws nothing.
  final List<Coordinates>? route;

  /// The road the driver is taking to the pickup, drawn over [route]; null or
  /// short draws nothing.
  final List<Coordinates>? approach;
  final Coordinates pickup;
  final Coordinates? dropoff;
  final Coordinates? carPosition;
  final double carBearing;

  /// Changes when the camera should refit to the new situation.
  final Object fitKey;

  /// Frames the whole [route] and the drop-off with the car, instead of the
  /// pickup and the approach.
  final bool fitRoute;

  /// How much of the bottom edge the sheet covers.
  final ValueListenable<double> bottomInset;

  /// How far down the map the banner's bottom edge sits.
  final double topInset;
  final TileProvider? tileProvider;

  /// Test hook: told the padding of every camera fit.
  @visibleForTesting
  static ValueChanged<EdgeInsets>? fitObserver;

  @override
  State<TripMap> createState() => _TripMapState();
}

class _TripMapState extends State<TripMap> {
  final MapController _controller = MapController();
  double _mapHeight = 0;
  bool _ready = false;
  bool _fitScheduled = false;

  @override
  void didUpdateWidget(TripMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.fitKey != widget.fitKey) _scheduleFit();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Fits after the frame, so the map and the sheet have their final sizes.
  void _scheduleFit() {
    if (!_ready || _fitScheduled) return;
    _fitScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _fitScheduled = false;
        if (mounted) _fit();
      })
      ..scheduleFrame();
  }

  void _recenter() {
    if (_ready) _fit();
  }

  void _fit() {
    final padding = RideCamera.padding(
      mapHeight: _mapHeight,
      top: widget.topInset,
      bottom: widget.bottomInset.value,
    );
    TripMap.fitObserver?.call(padding);
    RideCamera.fit(
      _controller,
      widget.fitRoute
          ? [
              ?widget.carPosition,
              widget.pickup,
              ?widget.dropoff,
              ...?widget.route,
            ]
          : [?widget.carPosition, widget.pickup, ...?widget.approach],
      padding,
      AppSizes.fitMaxZoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final route = widget.route;
    final approach = widget.approach;
    final dropoff = widget.dropoff;
    final car = widget.carPosition;
    return LayoutBuilder(
      builder: (context, constraints) {
        _mapHeight = constraints.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: widget.pickup.toLatLng(),
                initialZoom: AppConstants.mapInitialZoom,
                minZoom: AppConstants.mapMinZoom,
                maxZoom: AppConstants.mapMaxZoom,
                backgroundColor: colors.mapCanvas,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _ready = true;
                  _scheduleFit();
                },
              ),
              children: [
                MapTileLayer(tileProvider: widget.tileProvider),
                for (final path in [route, approach])
                  if (path != null && path.length >= 2)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [for (final point in path) point.toLatLng()],
                          strokeWidth: AppSizes.routeStrokeWidth,
                          color: colors.mapRoute,
                          borderStrokeWidth: AppSizes.routeBorderWidth,
                          borderColor: colors.mapRouteCasing,
                          strokeCap: StrokeCap.round,
                          strokeJoin: StrokeJoin.round,
                        ),
                      ],
                    ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: widget.pickup.toLatLng(),
                      width: LocationPin.width,
                      height: LocationPin.height,
                      alignment: Alignment.topCenter,
                      child: const LocationPin(kind: LocationPinKind.pickup),
                    ),
                    if (dropoff != null)
                      Marker(
                        point: dropoff.toLatLng(),
                        width: LocationPin.width,
                        height: LocationPin.height,
                        alignment: Alignment.topCenter,
                        child: const LocationPin(kind: LocationPinKind.dropoff),
                      ),
                    if (car != null)
                      Marker(
                        point: car.toLatLng(),
                        width: AppSizes.carMarkerHitBox,
                        height: AppSizes.carMarkerHitBox,
                        child: CarMarker(bearingDegrees: widget.carBearing),
                      ),
                  ],
                ),
                ValueListenableBuilder<double>(
                  valueListenable: widget.bottomInset,
                  child: const MapAttribution(),
                  builder: (context, inset, child) => Padding(
                    padding: EdgeInsets.only(bottom: inset),
                    child: child,
                  ),
                ),
              ],
            ),
            ValueListenableBuilder<double>(
              valueListenable: widget.bottomInset,
              builder: (context, inset, _) {
                final visible =
                    widget.topInset +
                        inset +
                        2 * AppSizes.mapControl +
                        AppSpacing.lg +
                        AppSpacing.sm <=
                    constraints.maxHeight;
                return Positioned(
                  right: AppSpacing.lg,
                  bottom: inset + AppSizes.mapControl + AppSpacing.lg,
                  child: AnimatedOpacity(
                    opacity: visible ? 1 : 0,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    child: IgnorePointer(
                      ignoring: !visible,
                      child: ExcludeSemantics(
                        excluding: !visible,
                        child: MapRoundButton(
                          icon: Icons.my_location,
                          iconColor: colors.location,
                          tooltip: context.l10n.rideRecenterTooltip,
                          onPressed: _recenter,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
