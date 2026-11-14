import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A ring that empties as [secondsLeft] runs down to zero, with the number in
/// the middle. It glides between seconds, or jumps when motion is reduced.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.secondsLeft,
    required this.totalSeconds,
  });

  final int secondsLeft;
  final int totalSeconds;

  static const Duration _tick = Duration(seconds: 1);

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    final colors = context.appColors;
    return Semantics(
      label: context.l10n.incomingRequestCountdownSemantics(secondsLeft),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: AppSizes.countdownRing,
        child: Stack(
          fit: StackFit.expand,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: (secondsLeft / totalSeconds).clamp(0, 1)),
              duration: reduced ? Duration.zero : _tick,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: AppSizes.countdownRingStroke,
                strokeCap: StrokeCap.round,
                backgroundColor: colors.outlineStrong,
                color: context.colorScheme.primary,
              ),
            ),
            Center(
              child: Text(
                '$secondsLeft',
                style: context.textTheme.headlineSmall?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
