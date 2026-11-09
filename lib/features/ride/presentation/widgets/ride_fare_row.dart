import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_type_icon.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// The ride type, how the rider pays, and what they pay.
class RideFareRow extends StatelessWidget {
  const RideFareRow({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.raised,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: SizedBox.square(
            dimension: AppSizes.placeTileLarge,
            child: Icon(ride.rideType.icon, color: colors.ink),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ride.rideType.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium,
              ),
              Text(
                ride.paymentMethod.label(l10n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(l10n.money(ride.fare.total), style: text.titleMedium),
      ],
    );
  }
}
