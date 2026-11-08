import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/car_marker.dart';
import 'package:rydr/core/widgets/current_location_marker.dart';
import 'package:rydr/core/widgets/location_pin.dart';
import 'package:rydr/core/widgets/location_pin_kind.dart';
import 'package:rydr/core/widgets/map_attribution.dart';
import 'package:rydr/core/widgets/map_tile_layer.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_route_layer.dart';
import 'package:rydr/features/rider_home/domain/entities/nearby_driver.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';

/// The basemap with nearby cars, the rider's own dot and the trip's pins.
/// Rotation is off, so a driver's bearing is also its angle on screen.
class RiderMap extends StatelessWidget {
  const RiderMap({
    super.key,
    required this.controller,
    required this.initialCenter,
    this.tileProvider,
    this.bottomInset = const AlwaysStoppedAnimation<double>(0),
  });

  final MapController controller;
  final Coordinates initialCenter;
  final TileProvider? tileProvider;

  /// How much of the map's bottom edge the sheet covers. The attribution
  /// stays just above it.
  final ValueListenable<double> bottomInset;

  @override
  Widget build(BuildContext context) {
    final drivers = context.select<NearbyDriversBloc, List<NearbyDriver>>(
      (bloc) => bloc.state.drivers,
    );
    final position = context.select<LocationBloc, Coordinates?>(
      (bloc) => bloc.state.position,
    );
    final pickupPin = context.select<BookingBloc, Coordinates?>(
      (bloc) => bloc.state.pickupSource == PickupSource.chosen
          ? bloc.state.pickup?.coordinates
          : null,
    );
    final dropoffPin = context.select<BookingBloc, Coordinates?>(
      (bloc) => bloc.state.dropoff?.coordinates,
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
        const TripRouteLayer(),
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
        if (pickupPin != null || dropoffPin != null)
          MarkerLayer(
            markers: [
              if (pickupPin != null)
                Marker(
                  point: pickupPin.toLatLng(),
                  width: LocationPin.width,
                  height: LocationPin.height,
                  alignment: Alignment.topCenter,
                  child: const LocationPin(kind: LocationPinKind.pickup),
                ),
              if (dropoffPin != null)
                Marker(
                  point: dropoffPin.toLatLng(),
                  width: LocationPin.width,
                  height: LocationPin.height,
                  alignment: Alignment.topCenter,
                  child: const LocationPin(kind: LocationPinKind.dropoff),
                ),
            ],
          ),
        ValueListenableBuilder<double>(
          valueListenable: bottomInset,
          child: const MapAttribution(),
          builder: (context, inset, child) => Padding(
            padding: EdgeInsets.only(bottom: inset),
            child: child,
          ),
        ),
      ],
    );
  }
}
