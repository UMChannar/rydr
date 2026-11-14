import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_online_toggle.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_stats_row.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_status_header.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_vehicle_card.dart';

/// The bottom sheet: status, daily stats, vehicle and the online toggle.
class DriverStatusSheet extends StatelessWidget {
  const DriverStatusSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight:
                MediaQuery.sizeOf(context).height *
                AppSizes.tripSheetCollapsedMax,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ExcludeSemantics(
                  child: Align(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.handle,
                        borderRadius: BorderRadius.circular(
                          AppSizes.dragHandle.height,
                        ),
                      ),
                      child: SizedBox.fromSize(size: AppSizes.dragHandle),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const DriverStatusHeader(),
                const SizedBox(height: AppSpacing.lg),
                const DriverStatsRow(),
                const SizedBox(height: AppSpacing.lg),
                const DriverVehicleCard(),
                const SizedBox(height: AppSpacing.lg),
                const DriverOnlineToggle(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
