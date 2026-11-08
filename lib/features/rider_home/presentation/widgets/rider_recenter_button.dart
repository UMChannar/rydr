import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/map_round_button.dart';

/// The recenter button, resting just above the attribution button, which sits
/// on the top edge of the sheet ([sheetInset] high). It fades out when the
/// sheet leaves no room for it between the sheet and the top controls.
class RiderRecenterButton extends StatelessWidget {
  const RiderRecenterButton({
    super.key,
    required this.sheetInset,
    required this.freeHeight,
    required this.onPressed,
  });

  final double sheetInset;

  /// Map height below the top controls.
  final double freeHeight;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final visible =
        sheetInset + 2 * AppSizes.mapControl + AppSpacing.lg + AppSpacing.sm <=
        freeHeight;
    return Positioned(
      right: AppSpacing.lg,
      bottom: sheetInset + AppSizes.mapControl + AppSpacing.lg,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        child: IgnorePointer(
          ignoring: !visible,
          child: ExcludeSemantics(
            excluding: !visible,
            child: MapRoundButton(
              icon: Icons.my_location,
              iconColor: context.appColors.location,
              tooltip: context.l10n.riderHomeRecenterTooltip,
              onPressed: onPressed,
            ),
          ),
        ),
      ),
    );
  }
}
