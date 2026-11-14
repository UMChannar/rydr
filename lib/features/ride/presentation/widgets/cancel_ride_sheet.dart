import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/services/cancellation_policy.dart';

class CancelRideSheet extends StatefulWidget {
  const CancelRideSheet({super.key, required this.status});
  final RideStatus status;

  @override
  State<CancelRideSheet> createState() => _CancelRideSheetState();
}

class _CancelRideSheetState extends State<CancelRideSheet> {
  CancelReason? _reason;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fee = CancellationPolicy.feeFor(widget.status);
    final labels = {
      CancelReason.driverTooSlow: l10n.rideCancelReasonSlow,
      CancelReason.plansChanged: l10n.rideCancelReasonPlans,
      CancelReason.bookedByMistake: l10n.rideCancelReasonMistake,
      CancelReason.wrongPickup: l10n.rideCancelReasonPickup,
      CancelReason.other: l10n.rideCancelReasonOther,
    };
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.rideCancelTitle,
                style: context.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.rideCancelSubtitle, style: context.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            Text(
              fee == 0
                  ? l10n.rideCancelNoFee
                  : l10n.rideCancelFee(l10n.money(fee)),
              style: context.textTheme.bodyMedium?.copyWith(
                color: fee == 0
                    ? context.appColors.success
                    : context.colorScheme.error,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            RadioGroup<CancelReason>(
              groupValue: _reason,
              onChanged: (value) => setState(() => _reason = value),
              child: Column(
                children: [
                  for (final reason in CancelReason.values)
                    RadioListTile<CancelReason>(
                      contentPadding: EdgeInsets.zero,
                      value: reason,
                      title: Text(labels[reason]!),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: l10n.rideKeepRide,
              onPressed: () => Navigator.of(context).pop(),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: AppSizes.buttonHeight,
              child: OutlinedButton(
                onPressed: _reason == null
                    ? null
                    : () => Navigator.of(context).pop(_reason),
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.colorScheme.error,
                ),
                child: Text(l10n.rideCancelConfirm),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
