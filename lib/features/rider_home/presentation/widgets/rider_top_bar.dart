import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/features/rider_home/presentation/widgets/nearby_drivers_pill.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar_button.dart';

/// Menu button, nearby-drivers pill and the rider's avatar.
class RiderTopBar extends StatelessWidget {
  const RiderTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        MapRoundButton(
          icon: Icons.menu,
          tooltip: context.l10n.riderHomeMenuTooltip,
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Expanded(child: Center(child: NearbyDriversPill())),
        const SizedBox(width: AppSpacing.sm),
        const ProfileAvatarButton(),
      ],
    );
  }
}
