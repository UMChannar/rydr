import 'package:flutter/material.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/widgets/highlighted_place_name.dart';
import 'package:rydr/features/booking/presentation/widgets/place_distance_text.dart';

/// One place in a list: icon tile, name (with the typed part in bold),
/// address and the distance from [origin].
class PlaceListTile extends StatelessWidget {
  const PlaceListTile({
    super.key,
    required this.place,
    required this.origin,
    required this.onTap,
    this.query = '',
    this.icon = Icons.place_outlined,
    this.emphasized = false,
  });

  final Place place;
  final Coordinates origin;
  final VoidCallback onTap;
  final String query;
  final IconData icon;

  /// Tints the icon tile with the accent colour (the top result).
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: emphasized ? colors.accentContainer : colors.raised,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.placeTile,
                    child: Icon(
                      icon,
                      size: AppSizes.placeIcon,
                      color: emphasized ? colors.accent : colors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HighlightedPlaceName(name: place.name, query: query),
                      if (place.address.isNotEmpty)
                        Text(
                          place.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                PlaceDistanceText(from: origin, to: place.coordinates),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
