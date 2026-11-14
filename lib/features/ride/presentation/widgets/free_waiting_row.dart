import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/duration_format.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/clock_tick.dart';
import 'package:rydr/features/ride/domain/services/trip_clock.dart';

/// The free waiting time left at the pickup, counting down each second.
/// Hidden until the driver's arrival time is known. Display only: running
/// out costs nothing.
class FreeWaitingRow extends StatelessWidget {
  const FreeWaitingRow({
    super.key,
    required this.arrivedAt,
    this.clock = const SystemClock(),
  });

  final DateTime? arrivedAt;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final arrived = arrivedAt;
    if (arrived == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    return ClockTick(
      clock: clock,
      builder: (context, now) {
        final left = TripClock.freeWaitingLeft(arrivedAt: arrived, now: now);
        final over = left == Duration.zero;
        final shown = Duration(seconds: (left.inMilliseconds / 1000).ceil());
        return MergeSemantics(
          child: Row(
            children: [
              Icon(Icons.timer_outlined, color: colors.muted),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  over ? l10n.rideFreeWaitingOver : l10n.rideFreeWaiting,
                  style: text.bodyMedium?.copyWith(
                    color: over ? colors.muted : null,
                  ),
                ),
              ),
              if (!over) ...[
                const SizedBox(width: AppSpacing.md),
                Text(
                  formatClock(shown),
                  style: text.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
