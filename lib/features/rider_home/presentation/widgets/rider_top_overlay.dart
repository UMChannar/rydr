import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/features/rider_home/presentation/widgets/location_status_chip.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_top_bar.dart';

/// The floating controls at the top of the map: the top bar and, when it
/// applies, the location status chip.
class RiderTopOverlay extends StatelessWidget {
  const RiderTopOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.sm,
        ),
        child: Column(
          children: [
            RiderTopBar(),
            SizedBox(height: AppSpacing.sm),
            LocationStatusChip(),
          ],
        ),
      ),
    );
  }
}
