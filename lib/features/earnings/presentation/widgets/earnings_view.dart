import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_state.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_chart_card.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_hero_card.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_period_toggle.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_recent_trips.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_skeleton.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_stat_tiles.dart';

/// The earnings screen, in its loading, empty, error and success states.
class EarningsView extends StatelessWidget {
  const EarningsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.select<EarningsBloc, EarningsState>(
      (bloc) => bloc.state,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.earningsTitle)),
      body: switch (state.status) {
        EarningsStatus.failure => ErrorView(
          message: l10n.earningsErrorTitle,
          onRetry: () => context.read<EarningsBloc>().add(
            const EarningsRefreshRequested(),
          ),
        ),
        EarningsStatus.empty => EmptyView(
          icon: Icons.payments_outlined,
          title: l10n.earningsEmptyTitle,
          message: l10n.earningsEmptyMessage,
          action: AppButton(
            label: l10n.earningsEmptyAction,
            onPressed: () => context.pop(),
          ),
        ),
        EarningsStatus.initial || EarningsStatus.loading => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.xl),
            physics: NeverScrollableScrollPhysics(),
            child: EarningsSkeleton(),
          ),
        ),
        EarningsStatus.success => SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              const EarningsPeriodToggle(),
              const SizedBox(height: AppSpacing.lg),
              EarningsHeroCard(
                period: state.period,
                earnings: state.selected.earnings,
                daily: state.daily,
              ),
              const SizedBox(height: AppSpacing.lg),
              EarningsChartCard(daily: state.daily),
              const SizedBox(height: AppSpacing.lg),
              EarningsStatTiles(summary: state.selected),
              if (state.recentTrips.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                EarningsRecentTrips(trips: state.recentTrips),
              ],
            ],
          ),
        ),
      },
    );
  }
}
