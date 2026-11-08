import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/booking/domain/entities/ride_option.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_option_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_type_icon.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';

/// One ride type of the trip: icon, name, seats, pickup ETA and fare. Part of
/// a radio group, so only one card is selected at a time.
class RideOptionCard extends StatelessWidget {
  const RideOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final RideOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final scheme = context.colorScheme;
    final text = context.textTheme;
    final type = option.type;
    final eta = option.pickupEta;
    final etaText = eta == null
        ? l10n.rideOptionNoDrivers
        : l10n.rideOptionEtaAway(eta.inMinutes);
    final tagline = type.tagline(l10n);
    final detail = tagline == null || eta == null
        ? etaText
        : l10n.rideOptionDetail(etaText, tagline);
    final fare = l10n.money(option.fare.total);
    return Semantics(
      container: true,
      label: '${type.label(l10n)}, ${type.seats(l10n)}, $detail, $fare',
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      onTap: onTap,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(
              minHeight: AppSizes.rideTypeOptionHeight,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.selectedSurface : scheme.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: selected ? scheme.primary : colors.outline,
                width: AppSizes.borderFocus,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: AppSizes.rideOptionIconWidth,
                  height: AppSizes.rideOptionIconHeight,
                  decoration: BoxDecoration(
                    color: selected ? scheme.primary : colors.raised,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    type.icon,
                    size: AppSizes.rideOptionIcon,
                    color: selected ? scheme.onPrimary : colors.ink,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(type.label(l10n), style: text.titleMedium),
                          Text(
                            type.seats(l10n),
                            style: text.labelSmall?.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        detail,
                        style: text.bodySmall?.copyWith(color: colors.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  fare,
                  style: text.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
