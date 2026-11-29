import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/earnings/domain/entities/earnings_period.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';

/// Today | Last 7 days.
class EarningsPeriodToggle extends StatelessWidget {
  const EarningsPeriodToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final period = context.select<EarningsBloc, EarningsPeriod>(
      (bloc) => bloc.state.period,
    );
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<EarningsPeriod>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: EarningsPeriod.today,
            label: Text(l10n.earningsToday),
          ),
          ButtonSegment(
            value: EarningsPeriod.last7Days,
            label: Text(l10n.earningsLast7Days),
          ),
        ],
        selected: {period},
        onSelectionChanged: (selection) => context.read<EarningsBloc>().add(
          EarningsPeriodSelected(selection.single),
        ),
      ),
    );
  }
}
