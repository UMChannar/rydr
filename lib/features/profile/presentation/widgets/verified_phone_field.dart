import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The read-only phone number the user signed in with.
class VerifiedPhoneField extends StatelessWidget {
  const VerifiedPhoneField({super.key, required this.phoneNumber});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.textTheme;
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profilePhoneLabel,
          style: text.labelMedium?.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.sm),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(AppRadius.control),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(child: Text(phoneNumber, style: text.titleLarge)),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Icons.check,
                    size: AppSizes.roleCheckIcon,
                    color: colors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    l10n.profilePhoneVerified,
                    style: text.labelLarge?.copyWith(color: colors.success),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
