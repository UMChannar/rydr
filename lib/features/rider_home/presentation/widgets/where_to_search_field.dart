import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// A search-styled row with two buttons: the search area, and "Map" to pick
/// the drop-off on the map.
class WhereToSearchField extends StatelessWidget {
  const WhereToSearchField({
    super.key,
    required this.onTap,
    required this.onMapTap,
  });

  final VoidCallback onTap;
  final VoidCallback onMapTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final radius = BorderRadius.circular(AppRadius.control);
    return Material(
      color: colors.raised,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSizes.searchFieldHeight,
        ),
        child: Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: onTap,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.searchFieldHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: AppSpacing.lg),
                      child: Row(
                        children: [
                          const Icon(Icons.search),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              l10n.riderHomeSearchHint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(color: colors.outline),
              child: const SizedBox(
                width: AppSizes.borderThin,
                height: AppSizes.searchDivider,
              ),
            ),
            Semantics(
              button: true,
              child: InkWell(
                onTap: onMapTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.searchFieldHeight,
                    minWidth: AppSizes.tapTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: AppSizes.reasonIcon,
                          color: colors.muted,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          l10n.riderHomePickOnMap,
                          style: text.bodySmall?.copyWith(
                            color: colors.muted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
