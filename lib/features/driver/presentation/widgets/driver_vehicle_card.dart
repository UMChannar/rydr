import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_type_icon.dart';
import 'package:rydr/features/profile/domain/entities/driver_details.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/profile/presentation/widgets/vehicle_color_l10n.dart';

/// The ride type and vehicle the driver signed up with.
class DriverVehicleCard extends StatelessWidget {
  const DriverVehicleCard({super.key});

  @override
  Widget build(BuildContext context) {
    final details = context.select<UserProfileBloc, DriverDetails?>(
      (bloc) => bloc.state.profile?.driverDetails,
    );
    if (details == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final vehicle = details.vehicle;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.raised,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: SizedBox.square(
                dimension: AppSizes.placeTile,
                child: Icon(details.rideType.icon, color: colors.accent),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    details.rideType.label(l10n),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  Text(
                    l10n.homeVehicleSummary(
                      vehicle.color.label(l10n),
                      vehicle.make,
                      vehicle.model,
                      vehicle.plate,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
