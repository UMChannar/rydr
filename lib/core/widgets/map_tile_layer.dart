import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/config/env.dart';
import 'package:rydr/core/constants/app_constants.dart';

/// CARTO raster tiles: Dark Matter in dark mode, Positron in light mode.
/// A null [tileProvider] uses the default network provider.
class MapTileLayer extends StatelessWidget {
  const MapTileLayer({super.key, this.tileProvider});

  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return TileLayer(
      urlTemplate: isDark ? Env.mapTileUrlDark : Env.mapTileUrlLight,
      userAgentPackageName: AppConstants.mapUserAgentPackageName,
      retinaMode: RetinaMode.isHighDensity(context),
      tileProvider: tileProvider,
    );
  }
}
