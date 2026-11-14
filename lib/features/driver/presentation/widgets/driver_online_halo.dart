import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The driver's own marker on the map with a pulsing halo. Reduced motion
/// leaves the halo still.
class DriverOnlineHalo extends StatefulWidget {
  const DriverOnlineHalo({super.key});

  @override
  State<DriverOnlineHalo> createState() => _DriverOnlineHaloState();
}

class _DriverOnlineHaloState extends State<DriverOnlineHalo>
    with SingleTickerProviderStateMixin {
  static const double _minScale = 0.4;
  static const double _startOpacity = 0.8;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final phase = reduced ? 0.5 : _controller.value;
              return Transform.scale(
                scale: _minScale + phase * (1 - _minScale),
                child: Opacity(
                  opacity: (1 - phase) * _startOpacity,
                  child: child,
                ),
              );
            },
            child: SizedBox.square(
              dimension: AppSizes.driverHalo,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withValues(alpha: AppOpacity.ring),
                ),
              ),
            ),
          ),
          SizedBox.square(
            dimension: AppSizes.driverMarker,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primary,
                border: Border.all(
                  color: context.appColors.surface,
                  width: AppSizes.pinBorder,
                ),
              ),
              child: Icon(
                Icons.navigation,
                size: AppSizes.driverMarkerIcon,
                color: scheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
