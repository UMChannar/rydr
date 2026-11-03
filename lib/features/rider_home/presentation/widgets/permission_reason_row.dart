import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One reason the app needs location: a tinted icon tile and a label.
class PermissionReasonRow extends StatelessWidget {
  const PermissionReasonRow({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.accentContainer,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: SizedBox.square(
            dimension: AppSizes.reasonIconTile,
            child: Icon(icon, size: AppSizes.reasonIcon, color: colors.accent),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(label, style: context.textTheme.titleMedium)),
      ],
    );
  }
}
