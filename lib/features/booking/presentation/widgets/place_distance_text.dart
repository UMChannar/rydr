import 'package:flutter/material.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/geo_math.dart';
import 'package:rydr/features/booking/domain/services/distance_formatter.dart';
import 'package:rydr/features/booking/presentation/widgets/formatted_distance_l10n.dart';

/// "6.4 km" between two points.
class PlaceDistanceText extends StatelessWidget {
  const PlaceDistanceText({super.key, required this.from, required this.to});

  final Coordinates from;
  final Coordinates to;

  @override
  Widget build(BuildContext context) {
    final distance = DistanceFormatter.format(GeoMath.distanceMeters(from, to));
    return Text(
      distance.label(context.l10n),
      maxLines: 1,
      style: context.textTheme.bodySmall?.copyWith(
        color: context.appColors.muted,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
