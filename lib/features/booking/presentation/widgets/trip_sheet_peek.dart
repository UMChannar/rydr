import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_option_card.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_options_message.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_options_skeleton.dart';
import 'package:rydr/features/booking/presentation/widgets/route_stats_line.dart';

/// The collapsed body of the trip sheet: the route stats and only the
/// selected ride type. Tapping the card opens the full list ([onExpand]).
class TripSheetPeek extends StatelessWidget {
  const TripSheetPeek({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: BlocBuilder<RideOptionsBloc, RideOptionsState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.quote != current.quote ||
            previous.selectedType != current.selectedType ||
            previous.failure != current.failure ||
            previous.emptyReason != current.emptyReason,
        builder: (context, state) {
          final option = state.selectedOption;
          final body = switch (state.status) {
            RideOptionsStatus.initial => RideOptionsMessage(
              icon: Icons.place_outlined,
              message: l10n.rideOptionsNeedPickup,
            ),
            RideOptionsStatus.empty => RideOptionsMessage(
              icon: state.emptyReason == RideOptionsEmptyReason.tooClose
                  ? Icons.near_me_disabled_outlined
                  : Icons.alt_route,
              message: state.emptyReason == RideOptionsEmptyReason.tooClose
                  ? l10n.rideOptionsTooClose
                  : l10n.rideOptionsNoRoute,
            ),
            RideOptionsStatus.failure => RideOptionsMessage(
              icon: Icons.error_outline,
              message: state.failure?.message ?? l10n.rideOptionsNoRoute,
              onRetry: () => context.read<RideOptionsBloc>().add(
                const RideOptionsRetried(),
              ),
            ),
            _ when option != null => RideOptionCard(
              option: option,
              selected: true,
              onTap: onExpand,
            ),
            _ => const RideOptionsSkeleton(single: true),
          };
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const RouteStatsLine(topPadding: AppSpacing.xs),
              // The progress bar lives in the gap, so refreshing never
              // changes the height of the peek.
              SizedBox(
                height: AppSpacing.sm,
                child: state.isRefreshing
                    ? Align(
                        child: LinearProgressIndicator(
                          semanticsLabel: l10n.rideOptionsLoadingSemantics,
                        ),
                      )
                    : null,
              ),
              body,
            ],
          );
        },
      ),
    );
  }
}
