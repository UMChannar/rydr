import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A star and the driver's rating out of 5.
class DriverRatingBadge extends StatelessWidget {
  const DriverRatingBadge({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final value = rating.toStringAsFixed(1);
    return Semantics(
      label: context.l10n.rideDriverRatingSemantics(value),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: AppSizes.ratingIcon,
            color: context.colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(value, style: context.textTheme.titleSmall),
        ],
      ),
    );
  }
}
