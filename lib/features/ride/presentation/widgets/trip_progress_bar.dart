import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_motion.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// How much of the trip is done. The bar glides to each new value, and jumps
/// under reduced motion. Screen readers get the percentage as its value.
class TripProgressBar extends StatelessWidget {
  const TripProgressBar({super.key, required this.fraction});

  /// Share of the trip covered, 0..1; values outside are clamped.
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final value = fraction.clamp(0.0, 1.0);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.contentSwitch;
    return Semantics(
      container: true,
      value: context.l10n.rideTripProgressSemantics((value * 100).round()),
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: value),
          duration: duration,
          builder: (context, shown, _) => LinearProgressIndicator(value: shown),
        ),
      ),
    );
  }
}
