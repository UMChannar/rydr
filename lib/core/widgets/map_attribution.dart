import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The map data and tile credits the basemap licences require.
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RichAttributionWidget(
      alignment: AttributionAlignment.bottomRight,
      showFlutterMapAttribution: false,
      attributions: [
        TextSourceAttribution(l10n.mapAttributionOsm),
        TextSourceAttribution(l10n.mapAttributionCarto),
      ],
    );
  }
}
