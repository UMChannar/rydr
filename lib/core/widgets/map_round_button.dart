import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A 48dp circular button floating over the map. Pass [icon], or [child] to
/// show something else (such as an avatar) inside the circle.
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({
    super.key,
    this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconColor,
    this.child,
  }) : assert(icon != null || child != null, 'Provide an icon or a child');

  final IconData? icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? iconColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        excludeSemantics: true,
        onTap: onPressed,
        child: Material(
          color: colors.surface,
          shape: const CircleBorder(),
          elevation: AppSizes.mapControlElevation,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: AppSizes.mapControl,
              child: Center(
                child: child ?? Icon(icon, color: iconColor ?? colors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
