import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Dims the map behind the incoming request sheet and keeps it from taking
/// touches.
class IncomingRequestScrim extends StatelessWidget {
  const IncomingRequestScrim({super.key});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: ColoredBox(
        color: context.appColors.strong.withValues(alpha: AppOpacity.scrim),
        child: const SizedBox.expand(),
      ),
    );
  }
}
