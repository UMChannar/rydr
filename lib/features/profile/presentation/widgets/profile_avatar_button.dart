import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar.dart';

/// The signed-in user's avatar on the map. Opens the menu drawer.
class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select<UserProfileBloc, UserProfile?>(
      (bloc) => bloc.state.profile,
    );
    return MapRoundButton(
      tooltip: context.l10n.riderHomeProfileTooltip,
      onPressed: () => Scaffold.of(context).openDrawer(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: context.appColors.surface,
            width: AppSizes.avatarBadgeBorder,
          ),
        ),
        child: ProfileAvatar(
          photoUrl: profile?.photoUrl,
          name: profile?.name,
          size: AppSizes.mapControl - 2 * AppSizes.avatarBadgeBorder,
        ),
      ),
    );
  }
}
