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

/// The ride type cards of the trip, in every state: no pickup yet, loading,
/// success, no route and failure with a retry.
class RideOptionsSection extends StatelessWidget {
  const RideOptionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: BlocBuilder<RideOptionsBloc, RideOptionsState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.quote != current.quote ||
            previous.selectedType != current.selectedType ||
            previous.failure != current.failure,
        builder: (context, state) {
          final quote = state.quote;
          final child = switch (state.status) {
            RideOptionsStatus.initial => RideOptionsMessage(
              icon: Icons.place_outlined,
              message: l10n.rideOptionsNeedPickup,
            ),
            RideOptionsStatus.loading => const RideOptionsSkeleton(),
            RideOptionsStatus.empty => RideOptionsMessage(
              icon: Icons.alt_route,
              message: l10n.rideOptionsNoRoute,
            ),
            RideOptionsStatus.failure => RideOptionsMessage(
              icon: Icons.error_outline,
              message: state.failure?.message ?? l10n.rideOptionsNoRoute,
              onRetry: () => context.read<RideOptionsBloc>().add(
                const RideOptionsRetried(),
              ),
            ),
            RideOptionsStatus.success when quote != null => Column(
              children: [
                for (final option in quote.options) ...[
                  if (option != quote.options.first)
                    const SizedBox(height: AppSpacing.sm),
                  RideOptionCard(
                    option: option,
                    selected: option.type == state.selectedType,
                    onTap: () => context.read<RideOptionsBloc>().add(
                      RideOptionsTypeSelected(option.type),
                    ),
                  ),
                ],
              ],
            ),
            RideOptionsStatus.success => const RideOptionsSkeleton(),
          };
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(key: ValueKey(state.status), child: child),
          );
        },
      ),
    );
  }
}
