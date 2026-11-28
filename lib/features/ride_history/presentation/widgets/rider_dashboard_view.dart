import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_bloc.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_event.dart';
import 'package:rydr/features/ride_history/presentation/bloc/rider_dashboard_state.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_dashboard_skeleton.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_spend_chart_card.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_spend_hero_card.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_top_destinations_card.dart';
import 'package:rydr/features/ride_history/presentation/widgets/rider_top_ride_type_card.dart';

/// The rider dashboard, in its loading, empty, error and success states.
class RiderDashboardView extends StatelessWidget {
  const RiderDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.select<RiderDashboardBloc, RiderDashboardState>(
      (bloc) => bloc.state,
    );
    final summary = state.summary;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.riderDashboardTitle)),
      body: switch (state.status) {
        RiderDashboardStatus.failure => ErrorView(
          message: l10n.riderDashboardErrorTitle,
          onRetry: () => context.read<RiderDashboardBloc>().add(
            const RiderDashboardRetryRequested(),
          ),
        ),
        RiderDashboardStatus.empty => EmptyView(
          icon: Icons.insights_outlined,
          title: l10n.riderDashboardEmptyTitle,
          message: l10n.riderDashboardEmptyMessage,
          action: AppButton(
            label: l10n.riderDashboardEmptyAction,
            onPressed: () => context.go(Routes.riderHome),
          ),
        ),
        RiderDashboardStatus.success when summary != null => SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              RiderSpendHeroCard(spent: summary.spent, trips: summary.trips),
              const SizedBox(height: AppSpacing.lg),
              RiderSpendChartCard(daily: summary.daily),
              if (summary.topRideType case final usage?) ...[
                const SizedBox(height: AppSpacing.lg),
                RiderTopRideTypeCard(usage: usage, totalTrips: summary.trips),
              ],
              if (summary.topDestinations.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                RiderTopDestinationsCard(
                  destinations: summary.topDestinations,
                ),
              ],
            ],
          ),
        ),
        _ => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.xl),
            physics: NeverScrollableScrollPhysics(),
            child: RiderDashboardSkeleton(),
          ),
        ),
      },
    );
  }
}
