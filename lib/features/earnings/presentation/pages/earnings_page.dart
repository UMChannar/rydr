import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/earnings/presentation/widgets/earnings_view.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';

/// The driver's earnings: totals for today or the last 7 days, a daily chart
/// and the latest trips.
class EarningsPage extends StatelessWidget {
  const EarningsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = context.read<UserProfileBloc>().state.profile?.uid;
    if (uid == null) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) =>
          sl<EarningsBloc>()..add(EarningsSubscriptionRequested(uid)),
      child: const EarningsView(),
    );
  }
}
