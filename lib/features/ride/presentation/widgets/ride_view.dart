import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/presentation/widgets/cancel_ride_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_no_driver_view.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_loading_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_searching_view.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_trip_view.dart';

/// The ride screen. Everything below the app bar renders from the ride's
/// status.
class RideView extends StatefulWidget {
  const RideView({super.key, required this.rideId, this.tileProvider});

  final String rideId;
  final TileProvider? tileProvider;

  @override
  State<RideView> createState() => _RideViewState();
}

class _RideViewState extends State<RideView> {
  ModalBottomSheetRoute<CancelReason>? _cancelSheet;

  Future<void> _cancel() async {
    final bloc = context.read<RideBloc>();
    final ride = bloc.state.ride;
    if (_cancelSheet != null ||
        ride == null ||
        bloc.state.action == RideActionStatus.submitting) {
      return;
    }
    final navigator = Navigator.of(context);
    final localizations = MaterialLocalizations.of(context);
    final sheet = ModalBottomSheetRoute<CancelReason>(
      builder: (_) => CancelRideSheet(status: ride.status),
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: true,
      useSafeArea: true,
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(
        localizations.bottomSheetLabel,
      ),
      modalBarrierColor: Theme.of(context).bottomSheetTheme.modalBarrierColor,
    );
    _cancelSheet = sheet;
    final reason = await navigator.push(sheet);
    if (!identical(_cancelSheet, sheet)) return;
    _cancelSheet = null;
    if (reason != null &&
        mounted &&
        !bloc.isClosed &&
        bloc.state.ride?.id == ride.id &&
        bloc.state.ride?.status == ride.status) {
      bloc.add(RideCancelRequested(reason));
    }
  }

  void _dismissCancelSheet() {
    final sheet = _cancelSheet;
    _cancelSheet = null;
    if (sheet == null || !sheet.isActive) return;
    final navigator = sheet.navigator!;
    if (sheet.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(sheet);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<RideBloc, RideState>(
          listenWhen: (previous, current) =>
              previous.ride?.status != current.ride?.status,
          listener: (context, state) {
            _dismissCancelSheet();
            if (state.ride?.status != RideStatus.cancelledByRider) return;
            final messenger = ScaffoldMessenger.of(context);
            context.go(Routes.riderHome);
            messenger.showSnackBar(SnackBar(content: Text(l10n.rideCancelled)));
          },
        ),
        BlocListener<RideBloc, RideState>(
          listenWhen: (previous, current) =>
              previous.retriedRideId != current.retriedRideId &&
              current.retriedRideId != null,
          listener: (context, state) =>
              context.go(Routes.riderRide(state.retriedRideId!)),
        ),
        BlocListener<RideBloc, RideState>(
          listenWhen: (previous, current) =>
              current.action == RideActionStatus.failure &&
              (previous.action != current.action ||
                  previous.actionFailure != current.actionFailure),
          listener: (context, state) {
            if (state.actionFailure case final failure?) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(failure.message)),
              );
            }
          },
        ),
      ],
      child: BlocBuilder<RideBloc, RideState>(
        builder: (context, state) {
          final isActive = state.ride != null && !state.ride!.status.isTerminal;
          final status = state.ride?.status;
          final cancellable = switch (status) {
            RideStatus.requested ||
            RideStatus.accepted ||
            RideStatus.driverArriving ||
            RideStatus.driverArrived => true,
            _ => false,
          };
          return PopScope(
            canPop: !isActive,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && cancellable) _cancel();
            },
            child: Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: !isActive,
                leading: cancellable ? BackButton(onPressed: _cancel) : null,
                title: Text(l10n.rideScreenTitle),
              ),
              body: switch (state) {
                RideState(status: RideViewStatus.failure, :final failure) =>
                  ErrorView(
                    message: (failure ?? const UnexpectedFailure()).message,
                    onRetry: () => context.read<RideBloc>().add(
                      RideSubscriptionRequested(widget.rideId),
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
                    RideStatus.requested => RideSearchingView(
                      ride: ride,
                      onCancel: state.action == RideActionStatus.submitting
                          ? null
                          : _cancel,
                    ),
                    RideStatus.accepted ||
                    RideStatus.driverArriving ||
                    RideStatus.driverArrived ||
                    RideStatus.inProgress ||
                    RideStatus.completed => RideTripView(
                      key: ValueKey(ride.id),
                      ride: ride,
                      tileProvider: widget.tileProvider,
                      onCancel: state.action == RideActionStatus.submitting
                          ? null
                          : _cancel,
                    ),
                    RideStatus.noDriverFound => RideNoDriverView(
                      ride: ride,
                      submitting: state.action == RideActionStatus.submitting,
                    ),
                    _ => Center(child: Text(l10n.rideStatusPlaceholder)),
                  },
                _ => const RideLoadingView(),
              },
            ),
          );
        },
      ),
    );
  }
}
