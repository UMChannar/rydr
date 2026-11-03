import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The pickup dot, a line and the drop-off square. Fills the height it is
/// given, so wrap it in an `IntrinsicHeight` or a sized box.
class RouteDotsConnector extends StatelessWidget {
  const RouteDotsConnector({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ExcludeSemantics(
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.ink,
                width: AppSizes.routeDotBorder,
              ),
            ),
            child: const SizedBox.square(dimension: AppSizes.routeDot),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: DecoratedBox(
                decoration: BoxDecoration(color: colors.outlineStrong),
                child: const SizedBox(width: AppSizes.routeConnectorWidth),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.colorScheme.primary,
              borderRadius: BorderRadius.circular(AppRadius.xs / 4),
              border: Border.all(
                color: colors.ink,
                width: AppSizes.routeConnectorWidth,
              ),
            ),
            child: const SizedBox.square(dimension: AppSizes.routeDot),
          ),
        ],
      ),
    );
  }
}
