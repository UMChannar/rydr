import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_palette.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One choice in the vehicle colour radio group. The tap area is 48dp; the
/// visible circle and its selection ring are smaller.
class VehicleColorSwatch extends StatelessWidget {
  const VehicleColorSwatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: label,
      enabled: enabled,
      onTap: enabled ? onTap : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: enabled ? onTap : null,
          child: SizedBox.square(
            dimension: AppSizes.colorSwatch,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: AppSizes.colorSwatchRing,
                height: AppSizes.colorSwatchRing,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected
                        ? context.colorScheme.primary
                        : AppPalette.transparent,
                    width: AppSizes.borderFocus,
                  ),
                ),
                child: Container(
                  width: AppSizes.colorSwatchDot,
                  height: AppSizes.colorSwatchDot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    border: Border.all(
                      color: colors.handle,
                      width: AppSizes.borderThin,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
