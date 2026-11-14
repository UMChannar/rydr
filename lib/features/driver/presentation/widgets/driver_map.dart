import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/map_attribution.dart';
import 'package:rydr/core/widgets/map_tile_layer.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_online_halo.dart';

/// The basemap, centred on the driver once their first fix arrives. It does
/// not follow the driver afterwards. Rotation is off, as on the rider map.
class DriverMap extends StatefulWidget {
  const DriverMap({
    super.key,
    this.tileProvider,
    this.bottomInset = const AlwaysStoppedAnimation<double>(0),
  });

  final TileProvider? tileProvider;

  /// How much of the map's bottom edge the sheet covers. The driver is
  /// centred in the band above it and the attribution stays above it.
  final ValueListenable<double> bottomInset;

  @override
  State<DriverMap> createState() => _DriverMapState();
}

class _DriverMapState extends State<DriverMap> {
  final MapController _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final position = context.select<DriverAvailabilityBloc, Coordinates?>(
      (bloc) => bloc.state.position,
    );
    return BlocListener<DriverAvailabilityBloc, DriverAvailabilityState>(
      listenWhen: (previous, current) =>
          previous.position == null && current.position != null,
      listener: (context, state) => _controller.move(
        state.position!.toLatLng(),
        AppConstants.mapInitialZoom,
        offset: Offset(0, -widget.bottomInset.value / 2),
      ),
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: (position ?? AppConstants.defaultMapCenter).toLatLng(),
          initialZoom: AppConstants.mapInitialZoom,
          minZoom: AppConstants.mapMinZoom,
          maxZoom: AppConstants.mapMaxZoom,
          backgroundColor: context.appColors.mapCanvas,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          MapTileLayer(tileProvider: widget.tileProvider),
          if (position != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: position.toLatLng(),
                  width: AppSizes.driverHalo,
                  height: AppSizes.driverHalo,
                  child: const DriverOnlineHalo(),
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
    );
  }
}
