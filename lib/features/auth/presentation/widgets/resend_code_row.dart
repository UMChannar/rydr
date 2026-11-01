import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class ResendCodeRow extends StatelessWidget {
  const ResendCodeRow({
    super.key,
    required this.secondsLeft,
    required this.isResending,
    required this.onResend,
  });

  final int secondsLeft;
  final bool isResending;
  final VoidCallback onResend;

  static String _format(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final muted = context.appColors.muted;
    if (secondsLeft > 0) {
      return Row(
        children: [
          Icon(Icons.schedule, color: muted),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              context.l10n.otpResendIn(_format(secondsLeft)),
              style: context.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
        ],
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton(
        onPressed: isResending ? null : onResend,
        child: Text(context.l10n.otpResend),
      ),
    );
  }
}
