import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/current_location_marker.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/core/widgets/location_pin_kind.dart';
import 'package:rydr/core/widgets/map_attribution.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/core/widgets/map_tile_layer.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_state.dart';
import 'package:rydr/features/booking/presentation/widgets/pick_on_map_address_card.dart';

/// A map with a fixed pin in the middle: drag the map, not the pin, and the
/// address under it is looked up once the map stops.
class PickOnMapView extends StatefulWidget {
  const PickOnMapView({
    super.key,
    required this.target,
    required this.initialCenter,
    this.currentPosition,
    this.distanceOrigin,
    this.tileProvider,
  });

  final PlaceTarget target;
  final Coordinates initialCenter;

  /// Drawn as the blue dot, when known.
  final Coordinates? currentPosition;

  /// The pickup, to show how far the drop-off pin is from it.
  final Coordinates? distanceOrigin;

  /// Null uses the default network tiles. Tests pass an offline provider.
  final TileProvider? tileProvider;

  @override
  State<PickOnMapView> createState() => _PickOnMapViewState();
}

class _PickOnMapViewState extends State<PickOnMapView> {
  final MapController _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    final center = Coordinates(camera.center.latitude, camera.center.longitude);
    final bloc = context.read<PickOnMapBloc>();
    if (bloc.state.center == center) return;
    bloc.add(PickOnMapCenterChanged(center));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final position = widget.currentPosition;
    final pinKind = widget.target == PlaceTarget.pickup
        ? LocationPinKind.pickup
        : LocationPinKind.dropoff;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: widget.initialCenter.toLatLng(),
                    initialZoom: AppConstants.mapInitialZoom,
                    minZoom: AppConstants.mapMinZoom,
                    maxZoom: AppConstants.mapMaxZoom,
                    backgroundColor: colors.mapCanvas,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                    ),
                    onPositionChanged: _onPositionChanged,
                  ),
                  children: [
                    MapTileLayer(tileProvider: widget.tileProvider),
                    if (position != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: position.toLatLng(),
                            width: AppSizes.userDotHalo,
                            height: AppSizes.userDotHalo,
                            child: const CurrentLocationMarker(),
                          ),
                        ],
                      ),
                    const MapAttribution(),
                  ],
                ),
                IgnorePointer(
                  child: BlocSelector<PickOnMapBloc, PickOnMapState, bool>(
                    selector: (state) => state.status == PickOnMapStatus.moving,
                    builder: (context, moving) => Center(
                      child: AnimatedPadding(
                        duration: duration,
                        padding: EdgeInsets.only(
                          bottom:
                              LocationPin.height + (moving ? AppSpacing.sm : 0),
                        ),
                        child: LocationPin(kind: pinKind),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        MapRoundButton(
                          icon: Icons.arrow_back,
                          tooltip: l10n.placeSearchBack,
                          onPressed: context.pop,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: colors.strong,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.md + AppSpacing.xs / 2,
                                vertical: AppSpacing.md,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.open_with,
                                    size: AppSizes.reasonIcon,
                                    color: colors.onStrong,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10n.pickOnMapMoving,
                                      style: context.textTheme.titleSmall
                                          ?.copyWith(color: colors.onStrong),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          PickOnMapAddressCard(
            target: widget.target,
            distanceOrigin: widget.distanceOrigin,
          ),
        ],
      ),
    );
  }
}
