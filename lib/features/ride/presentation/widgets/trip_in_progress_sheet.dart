import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/clock_tick.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/domain/services/trip_eta.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/assigned_driver_row.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_actions_row.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_progress_bar.dart';

/// The bottom sheet during the trip: where it ends, the minutes left, the
/// clock time of arrival, how far along it is and who is driving. Without a
/// [progress] (no live position) the minutes, arrival time and bar are left
/// out rather than shown stale. It scrolls inside [maxHeight] when text is
/// large.
class TripInProgressSheet extends StatelessWidget {
  const TripInProgressSheet({
    super.key,
    required this.dropoffName,
    required this.progress,
    required this.profileStatus,
    required this.profile,
    required this.shareText,
    required this.maxHeight,
    this.clock = const SystemClock(),
  });

  final String dropoffName;
  final RouteProgress? progress;
  final DriverProfileStatus profileStatus;
  final DriverPublicProfile? profile;

  /// What the Share live trip button sends.
  final String shareText;
  final double maxHeight;
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final live = progress;
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.rideArrivingAt(dropoffName),
                  style: text.titleLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (live != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  ClockTick(
                    clock: clock,
                    builder: (context, now) {
                      final minutes = TripEta.displayMinutes(live.remaining);
                      final arrival = DateFormat.jm(
                        Localizations.localeOf(context).toString(),
                      ).format(now.add(live.remaining).toLocal());
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Semantics(
                            container: true,
                            label: l10n.rideEtaSemantics(minutes),
                            child: ExcludeSemantics(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text('$minutes', style: text.headlineSmall),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    l10n.rideEtaMinutesUnit,
                                    style: text.bodyMedium?.copyWith(
                                      color: colors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              l10n.rideArrivalTime(arrival),
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium?.copyWith(
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TripProgressBar(fraction: live.fraction),
                ],
                const Divider(height: AppSpacing.xl),
                AssignedDriverRow(status: profileStatus, profile: profile),
                const SizedBox(height: AppSpacing.md),
                TripActionsRow(
                  phone: profile?.phone,
                  shareLabel: l10n.rideShareLiveTrip,
                  shareText: shareText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
