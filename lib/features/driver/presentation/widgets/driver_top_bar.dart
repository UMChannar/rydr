import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_earnings_pill.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar_button.dart';

/// Menu button, today's earnings and the driver's avatar.
class DriverTopBar extends StatelessWidget {
  const DriverTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            MapRoundButton(
              icon: Icons.menu,
              tooltip: context.l10n.driverMenuTooltip,
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
            const SizedBox(width: AppSpacing.sm),
            const Expanded(child: Center(child: DriverEarningsPill())),
            const SizedBox(width: AppSpacing.sm),
            const ProfileAvatarButton(),
          ],
        ),
      ),
    );
  }
}
