import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/car_marker.dart';
import 'package:rydr/core/widgets/current_location_marker.dart';
import 'package:rydr/core/widgets/map_attribution.dart';
import 'package:rydr/core/widgets/map_tile_layer.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';

/// The basemap with nearby cars and the rider's own dot. Rotation is off, so
/// a driver's bearing is also its angle on screen.
class RiderMap extends StatelessWidget {
  const RiderMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    this.tileProvider,
  });

  final MapController controller;
  final Coordinates initialCenter;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final drivers = context.select<NearbyDriversBloc, List<NearbyDriver>>(
      (bloc) => bloc.state.drivers,
    );
    final position = context.select<LocationBloc, Coordinates?>(
      (bloc) => bloc.state.position,
    );
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: initialCenter.toLatLng(),
        initialZoom: AppConstants.mapInitialZoom,
        minZoom: AppConstants.mapMinZoom,
        maxZoom: AppConstants.mapMaxZoom,
        backgroundColor: context.appColors.mapCanvas,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        MapTileLayer(tileProvider: tileProvider),
        MarkerLayer(
          markers: [
            for (final driver in drivers)
              Marker(
                key: ValueKey(driver.id),
                point: driver.position.toLatLng(),
                width: AppSizes.carMarkerHitBox,
                height: AppSizes.carMarkerHitBox,
                child: CarMarker(bearingDegrees: driver.bearing),
              ),
          ],
        ),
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
        const Padding(
          padding: EdgeInsets.only(bottom: AppRadius.sheet),
          child: MapAttribution(),
        ),
      ],
    );
  }
}
