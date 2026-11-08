import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';

/// The pinned top of the trip sheet: a drag handle that also works as a
/// button to expand or collapse the sheet, and the clear-trip button.
class TripSheetHeader extends StatelessWidget {
  const TripSheetHeader({
    super.key,
    required this.expanded,
    required this.onToggle,
  });

  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return ColoredBox(
      color: colors.surface,
      child: SizedBox(
        height: AppSizes.tapTarget,
        child: Row(
          children: [
            const SizedBox(width: AppSizes.tapTarget),
            Expanded(
              child: Semantics(
                button: true,
                expanded: expanded,
                label: expanded ? l10n.tripSheetCollapse : l10n.tripSheetExpand,
                onTap: onToggle,
                excludeSemantics: true,
                child: InkWell(
                  onTap: onToggle,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.handle,
                        borderRadius: BorderRadius.circular(
                          AppSizes.dragHandle.height,
                        ),
                      ),
                      child: SizedBox.fromSize(size: AppSizes.dragHandle),
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.tripSummaryClear,
              onPressed: () =>
                  context.read<BookingBloc>().add(const BookingCleared()),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}
