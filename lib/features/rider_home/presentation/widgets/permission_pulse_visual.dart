import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Pulsing rings around a location badge. [denied] swaps the pin for a
/// crossed-out one and the amber for red. The rings hold still when the
/// system asks for reduced motion.
class PermissionPulseVisual extends StatefulWidget {
  const PermissionPulseVisual({super.key, required this.denied});

  final bool denied;

  @override
  State<PermissionPulseVisual> createState() => _PermissionPulseVisualState();
}

class _PermissionPulseVisualState extends State<PermissionPulseVisual>
    with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(milliseconds: 2400);
  static const double _minScale = 0.3;
  static const double _stillPhaseA = 0.45;
  static const double _stillPhaseB = 0.95;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _period,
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

  Widget _ring(Color color, double phase) {
    final t = Curves.easeOut.transform(phase);
    return Positioned.fill(
      child: Transform.scale(
        scale: _minScale + (1 - _minScale) * t,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: color.a * (1 - phase)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final still = MediaQuery.disableAnimationsOf(context);
    final ringColor = widget.denied
        ? colors.danger.withValues(alpha: AppOpacity.tintStrong)
        : context.colorScheme.primary.withValues(alpha: AppOpacity.ring);
    final badgeColor = widget.denied
        ? colors.danger.withValues(alpha: AppOpacity.tintStrong)
        : context.colorScheme.primary;
    final iconColor = widget.denied
        ? colors.danger
        : context.colorScheme.onPrimary;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppSizes.permissionVisual,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final a = still ? _stillPhaseA : _controller.value;
            final b = still ? _stillPhaseB : (_controller.value + 0.5) % 1;
            return Stack(
              alignment: Alignment.center,
              children: [
                _ring(ringColor, a),
                _ring(ringColor, b),
                Material(
                  color: colors.surface,
                  shape: const CircleBorder(),
                  elevation: AppSizes.mapControlElevation,
                  child: const SizedBox.square(
                    dimension: AppSizes.permissionInnerCircle,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: badgeColor,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.permissionBadge,
                    child: Icon(
                      widget.denied
                          ? Icons.location_off_outlined
                          : Icons.place_outlined,
                      size: AppSizes.permissionBadgeIcon,
                      color: iconColor,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
