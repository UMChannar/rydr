import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Decorative search rings; reduced motion leaves a static illustration.
class SearchingRadar extends StatefulWidget {
  const SearchingRadar({super.key});

  @override
  State<SearchingRadar> createState() => _SearchingRadarState();
}

class _SearchingRadarState extends State<SearchingRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else {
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
    final colors = context.appColors;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppSizes.previewDecorLarge,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) => Stack(
            alignment: Alignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                Builder(
                  builder: (context) {
                    final phase = reduced
                        ? (i + 1) / 3
                        : (_controller.value + i / 3) % 1;
                    return Transform.scale(
                      scale: 0.2 + phase * 0.8,
                      child: Opacity(
                        opacity: (1 - phase) * 0.6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.accentContainer,
                            border: Border.all(
                              color: colors.accent,
                              width: AppSizes.borderFocus,
                            ),
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    );
                  },
                ),
              CircleAvatar(
                radius: AppSizes.avatarSmall / 2,
                backgroundColor: colors.strong,
                child: Icon(Icons.directions_car, color: colors.onStrongAccent),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
