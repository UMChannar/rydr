import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Dims the map while the driver is offline. Ignores touches, so the map
/// stays usable.
class DriverOfflineVeil extends StatelessWidget {
  const DriverOfflineVeil({super.key, required this.visible});

  final bool visible;

  static const Duration _duration = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? AppOpacity.offlineVeil : 0,
        duration: reduced ? Duration.zero : _duration,
        child: ColoredBox(
          color: context.appColors.background,
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
