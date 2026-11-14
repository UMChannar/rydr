import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride/domain/entities/driver_payout.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_event.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_state.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_action_problem.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_state.dart';
import 'package:rydr/features/ride/presentation/widgets/collect_cash_view.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_stack.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_unavailable_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_loading_view.dart';

/// The driver's active trip. While the trip runs, and on the completion
/// screen, the system back button does nothing; the only way out is the
/// completion screen's button (or the rider cancelling).
class DriverTripView extends StatelessWidget {
  const DriverTripView({super.key, required this.rideId, this.tileProvider});

  final String rideId;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<DriverTripBloc, DriverTripState>(
          listenWhen: (previous, current) =>
              previous.ride?.status != current.ride?.status &&
              current.ride?.status == RideStatus.cancelledByRider,
          listener: (context, state) {
            final messenger = ScaffoldMessenger.of(context);
            context.pop();
            messenger.showSnackBar(
              SnackBar(content: Text(l10n.driverTripRiderCancelled)),
            );
          },
        ),
        BlocListener<DriverTripBloc, DriverTripState>(
          listenWhen: (previous, current) =>
              current.action == RideActionStatus.failure &&
              previous.actionFailureId != current.actionFailureId,
          listener: (context, state) {
            if (state.actionFailure case final failure?) {
              final bloc = context.read<DriverTripBloc>();
              final settingOff = state.ride?.status == RideStatus.accepted;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(failure.message),
                  action: settingOff
                      ? SnackBarAction(
                          label: l10n.driverTripRetry,
                          onPressed: () =>
                              bloc.add(const DriverTripHeadingRequested()),
                        )
                      : null,
                ),
              );
            }
          },
        ),
        BlocListener<TripActionsCubit, TripActionsState>(
          listenWhen: (previous, current) =>
              previous.noticeId != current.noticeId && current.problem != null,
          listener: (context, state) {
            final message = switch (state.problem!) {
              TripActionProblem.call => l10n.rideCallFailed,
              TripActionProblem.share => l10n.rideShareFailed,
              TripActionProblem.directions => l10n.rideDirectionsFailed,
            };
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(message)));
          },
        ),
      ],
      child: BlocBuilder<DriverTripBloc, DriverTripState>(
        builder: (context, state) {
          final ride = state.ride;
          final leaving = ride == null || !_staysOnTrip(ride.status);
          return PopScope(
            canPop: leaving,
            child: Scaffold(
              appBar: ride == null || leaving ? AppBar() : null,
              body: switch (state) {
                DriverTripState(
                  status: RideViewStatus.failure,
                  :final failure,
                ) =>
                  ErrorView(
                    message: (failure ?? const UnexpectedFailure()).message,
                    onRetry: () => context.read<DriverTripBloc>().add(
                      DriverTripSubscriptionRequested(rideId),
                    ),
                  ),
                DriverTripState(status: RideViewStatus.empty) =>
                  const DriverTripUnavailableView(),
                DriverTripState(
                  status: RideViewStatus.success,
                  :final ride?,
                  :final payout,
                ) =>
                  _body(ride, payout),
                _ => const RideLoadingView(),
              },
            ),
          );
        },
      ),
    );
  }

  /// Statuses the driver works through, and the completion screen after them.
  /// Any other status means the ride is no longer theirs to work on.
  static bool _staysOnTrip(RideStatus status) => switch (status) {
    RideStatus.accepted ||
    RideStatus.driverArriving ||
    RideStatus.driverArrived ||
    RideStatus.inProgress ||
    RideStatus.completed => true,
    _ => false,
  };

  Widget _body(Ride ride, DriverPayout? payout) => switch (ride.status) {
    RideStatus.accepted ||
    RideStatus.driverArriving ||
    RideStatus.driverArrived ||
    RideStatus.inProgress =>
      ride.driverId == null
          ? const RideLoadingView()
          : BlocProvider(
              key: ValueKey(ride.id),
              create: (_) => sl<DriverTrackingBloc>()
                ..add(
                  DriverTrackingStarted(
                    driverId: ride.driverId!,
                    pickup: ride.pickup.coordinates,
                    rideType: ride.rideType,
                    tripRoute: ride.route,
                    loadProfile: false,
                  ),
                ),
              child: DriverTripStack(ride: ride, tileProvider: tileProvider),
            ),
    RideStatus.completed when payout != null => CollectCashView(
      ride: ride,
      payout: payout,
    ),
    RideStatus.completed => const RideLoadingView(),
    _ => const DriverTripUnavailableView(),
  };
}
