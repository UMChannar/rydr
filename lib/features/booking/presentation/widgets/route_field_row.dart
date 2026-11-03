import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// One editable line of the route card, with a clear button while it has text.
class RouteFieldRow extends StatelessWidget {
  const RouteFieldRow({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.semanticsLabel,
    required this.onChanged,
    required this.onClear,
    this.isCurrentLocation = false,
    this.textInputAction = TextInputAction.search,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final String semanticsLabel;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  /// Shows the text in the location blue: it is the rider's position, not
  /// something they typed.
  final bool isCurrentLocation;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final style = context.textTheme.titleMedium?.copyWith(
      color: isCurrentLocation ? colors.onLocationContainer : colors.ink,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              label: semanticsLabel,
              textField: true,
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                onChanged: onChanged,
                textInputAction: textInputAction,
                style: style,
                maxLines: 1,
                decoration: InputDecoration(
                  hintText: hint,
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              if (controller.text.isEmpty) {
                return const SizedBox(width: AppSpacing.sm);
              }
              return IconButton(
                tooltip: context.l10n.placeSearchClear,
                onPressed: onClear,
                constraints: const BoxConstraints.tightFor(
                  width: AppSizes.tapTarget,
                  height: AppSizes.tapTarget,
                ),
                icon: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.outline,
                  ),
                  child: SizedBox.square(
                    dimension: AppSizes.clearButton,
                    child: Icon(
                      Icons.close,
                      size: AppSizes.clearIcon,
                      color: colors.ink,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
