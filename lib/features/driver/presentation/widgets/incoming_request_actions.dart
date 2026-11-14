import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';

/// Decline on the left, Accept on the right. While [isSubmitting] Accept shows
/// a spinner and Decline is disabled.
class IncomingRequestActions extends StatelessWidget {
  const IncomingRequestActions({
    super.key,
    required this.isSubmitting,
    required this.onAccept,
    required this.onDecline,
  });

  final bool isSubmitting;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: AppSizes.buttonHeight,
            child: OutlinedButton(
              onPressed: isSubmitting ? null : onDecline,
              child: Text(
                l10n.incomingRequestDecline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          flex: 2,
          child: AppButton(
            label: l10n.incomingRequestAccept,
            isLoading: isSubmitting,
            onPressed: onAccept,
          ),
        ),
      ],
    );
  }
}
