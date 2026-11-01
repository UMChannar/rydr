import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: SizedBox.square(
            dimension: AppSizes.logoMark,
            child: Icon(
              Icons.near_me,
              color: scheme.onPrimary,
              size: AppSizes.logoIcon,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(context.l10n.appWordmark, style: context.textTheme.headlineSmall),
      ],
    );
  }
}
