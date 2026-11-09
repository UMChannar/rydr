import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_loading_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_requested_view.dart';

/// The ride screen. Everything below the app bar renders from the ride's
/// status.
class RideView extends StatelessWidget {
  const RideView({super.key, required this.rideId});

  final String rideId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: BlocBuilder<RideBloc, RideState>(
        builder: (context, state) => switch (state) {
          RideState(status: RideViewStatus.failure, :final failure) =>
            ErrorView(
              message: (failure ?? const UnexpectedFailure()).message,
              onRetry: () => context.read<RideBloc>().add(
                RideSubscriptionRequested(rideId),
              ),
            ),
          RideState(status: RideViewStatus.empty) => EmptyView(
            icon: Icons.search_off,
            title: l10n.rideNotFoundTitle,
            message: l10n.rideNotFoundMessage,
            action: AppButton(
              label: l10n.rideBackToHome,
              onPressed: () => context.go(Routes.riderHome),
            ),
          ),
          RideState(status: RideViewStatus.success, :final ride?) =>
            switch (ride.status) {
              RideStatus.requested => RideRequestedView(ride: ride),
              // Each later status gets its own view with the state machine.
              _ => RideRequestedView(ride: ride),
            },
          _ => const RideLoadingView(),
        },
      ),
    );
  }
}
