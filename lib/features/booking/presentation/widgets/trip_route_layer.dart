import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';

/// The route of the quoted trip as a line on the map. Draws nothing until a
/// quote arrives.
class TripRouteLayer extends StatelessWidget {
  const TripRouteLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final points = context.select<RideOptionsBloc, List<Coordinates>?>(
      (bloc) => bloc.state.quote?.route.points,
    );
    if (points == null || points.length < 2) return const SizedBox.shrink();
    final colors = context.appColors;
    return PolylineLayer(
      polylines: [
        Polyline(
          points: [for (final point in points) point.toLatLng()],
          strokeWidth: AppSizes.routeStrokeWidth,
          color: colors.mapRoute,
          borderStrokeWidth: AppSizes.routeBorderWidth,
          borderColor: colors.mapRouteCasing,
          strokeCap: StrokeCap.round,
          strokeJoin: StrokeJoin.round,
        ),
      ],
    );
  }
}
