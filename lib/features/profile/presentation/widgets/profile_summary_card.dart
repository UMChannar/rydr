import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/profile/domain/entities/user_profile.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';

/// TEMPORARY: shows the saved profile on the placeholder homes until the real
/// home and profile screens exist.
class ProfileSummaryCard extends StatelessWidget {
  const ProfileSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.select<UserProfileBloc, UserProfile?>(
      (bloc) => bloc.state.profile,
    );
    final name = profile?.name;
    if (profile == null || name == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final text = context.textTheme;
    final muted = text.bodySmall?.copyWith(color: context.appColors.muted);
    final driver = profile.driverDetails;
    final email = profile.email;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          children: [
            ProfileAvatar(
              photoUrl: profile.photoUrl,
              name: name,
              size: AppSizes.avatarSmall,
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: text.titleLarge),
                  if (driver != null) ...[
                    Text(
                      l10n.homeVehicleSummary(
                        driver.vehicle.color.label(l10n),
                        driver.vehicle.make,
                        driver.vehicle.model,
                        driver.vehicle.plate,
                      ),
                      style: muted,
                    ),
                    Text(
                      l10n.homeDriverRideType(driver.rideType.label(l10n)),
                      style: muted,
                    ),
                  ] else if (email != null)
                    Text(email, style: muted),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
