import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// The small spaced-out caption above a list section.
class PlaceSectionHeader extends StatelessWidget {
  const PlaceSectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(
          title.toUpperCase(),
          style: context.textTheme.labelMedium?.copyWith(
            color: context.appColors.muted,
          ),
        ),
      ),
    );
  }
}
