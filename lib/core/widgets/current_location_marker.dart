import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The blue "you are here" dot with a soft halo.
class CurrentLocationMarker extends StatelessWidget {
  const CurrentLocationMarker({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ExcludeSemantics(
      child: Center(
        child: Container(
          width: AppSizes.userDotHalo,
          height: AppSizes.userDotHalo,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.location.withValues(alpha: AppOpacity.tintMedium),
          ),
          child: Container(
            width: AppSizes.userDot,
            height: AppSizes.userDot,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.location,
              border: Border.all(
                color: colors.surface,
                width: AppSizes.userDotRing,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
