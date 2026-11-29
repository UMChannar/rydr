import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/ride_history/domain/entities/top_destination.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_destination_row.dart';

/// The places the rider went to most.
class RiderTopDestinationsCard extends StatelessWidget {
  const RiderTopDestinationsCard({super.key, required this.destinations});

  final List<TopDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.outline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.riderDashboardTopDestinations,
              style: context.textTheme.titleSmall,
            ),
            for (final destination in destinations) ...[
              const SizedBox(height: AppSpacing.md),
              RiderDestinationRow(destination: destination),
            ],
          ],
        ),
      ),
    );
  }
}
