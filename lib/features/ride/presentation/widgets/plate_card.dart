import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The vehicle's number plate, large, for matching against the car at the
/// pickup. A long plate or a large text scale shrinks the text instead of
/// overflowing.
class PlateCard extends StatelessWidget {
  const PlateCard({super.key, required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return Semantics(
      label: '${l10n.rideMatchPlate}. ${l10n.ridePlateSemantics(plate)}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.raised,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: colors.outlineStrong),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.rideMatchPlate.toUpperCase(),
                style: text.labelSmall?.copyWith(color: colors.muted),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.xs),
              SizedBox(
                width: double.infinity,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(plate, maxLines: 1, style: text.headlineMedium),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
