import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A list row that sets the pickup back to the rider's position.
class UseCurrentLocationTile extends StatelessWidget {
  const UseCurrentLocationTile({super.key, required this.onTap});

  final VoidCallback onTap;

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
                    color: colors.locationContainer,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.placeTile,
                    child: Icon(
                      Icons.my_location,
                      size: AppSizes.placeIcon,
                      color: colors.onLocationContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    context.l10n.placeSearchUseCurrentLocation,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: colors.onLocationContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
