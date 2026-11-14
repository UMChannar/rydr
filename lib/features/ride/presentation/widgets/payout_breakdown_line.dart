import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One row of the payout breakdown: a label and its amount, read as one item.
class PayoutBreakdownLine extends StatelessWidget {
  const PayoutBreakdownLine({
    super.key,
    required this.label,
    required this.amount,
    this.style,
  });

  final String label;
  final String amount;

  /// Defaults to the body text style.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final resolved = style ?? context.textTheme.bodyMedium;
    return MergeSemantics(
      child: Row(
        children: [
          Expanded(child: Text(label, style: resolved)),
          const SizedBox(width: AppSpacing.md),
          Text(amount, style: resolved),
        ],
      ),
    );
  }
}
