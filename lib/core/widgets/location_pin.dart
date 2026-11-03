import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/location_pin_kind.dart';

/// A map pin whose tip is the bottom centre of the widget. Decorative: the
/// surrounding screen describes the place.
class LocationPin extends StatelessWidget {
  const LocationPin({super.key, required this.kind});

  static const double width = AppSizes.pinHead;
  static const double height = AppSizes.pinHead + AppSizes.pinStemHeight;

  final LocationPinKind kind;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDropoff = kind == LocationPinKind.dropoff;
    final ringColor = isDropoff ? context.colorScheme.primary : colors.surface;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: Column(
          children: [
            Material(
              color: colors.strong,
              elevation: AppSizes.pinElevation,
              shape: CircleBorder(
                side: BorderSide(color: ringColor, width: AppSizes.pinBorder),
              ),
              child: SizedBox.square(
                dimension: AppSizes.pinHead,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ringColor,
                      shape: isDropoff ? BoxShape.rectangle : BoxShape.circle,
                      borderRadius: isDropoff
                          ? BorderRadius.circular(AppRadius.xs / 2)
                          : null,
                    ),
                    child: const SizedBox.square(dimension: AppSizes.pinCore),
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.strong,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(AppSizes.pinStemWidth / 2),
                ),
              ),
              child: const SizedBox(
                width: AppSizes.pinStemWidth,
                height: AppSizes.pinStemHeight,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
