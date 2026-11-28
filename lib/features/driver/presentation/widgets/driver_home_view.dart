import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/measure_size.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_event.dart';
import 'package:rydr/features/driver/presentation/bloc/driver_availability_state.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_bloc.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_event.dart';
import 'package:rydr/features/driver/presentation/bloc/incoming_request_state.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_map.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_offline_veil.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_status_sheet.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_scrim.dart';
import 'package:rydr/features/driver/presentation/widgets/incoming_request_sheet.dart';
import 'package:rydr/features/driver/presentation/widgets/driver_top_bar.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_event.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_drawer.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_entry.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/rider_home/domain/entities/location_settings_target.dart';
import 'package:rydr/features/ride/domain/entities/open_ride_requests_query.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';

/// The driver's home: the map, a veil while offline, the top bar and the
/// status sheet with the online toggle, which an incoming request replaces.
class DriverHomeView extends StatefulWidget {
  const DriverHomeView({super.key, this.tileProvider});

  /// Null uses the default network tiles. Tests pass an offline provider.
  final TileProvider? tileProvider;

  @override
  State<DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<DriverHomeView> {
  /// Pixel height of the sheet, for the map's attribution and camera.
  final ValueNotifier<double> _sheetInset = ValueNotifier<double>(0);

  @override
  void dispose() {
    _sheetInset.dispose();
    super.dispose();
  }

  /// Floats above the status sheet so the toggle stays reachable.
  void _showMessage(String message, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            _sheetInset.value + AppSpacing.sm,
          ),
        ),
      );

  void _showLocationProblem(DriverLocationProblem problem) {
    final l10n = context.l10n;
    final bloc = context.read<DriverAvailabilityBloc>();
    final (message, target) = switch (problem) {
      DriverLocationProblem.permissionDenied => (
        l10n.driverLocationDenied,
        LocationSettingsTarget.app,
      ),
      DriverLocationProblem.permissionBlocked => (
        l10n.driverLocationDenied,
        LocationSettingsTarget.app,
      ),
      DriverLocationProblem.servicesOff => (
        l10n.driverLocationServicesOff,
        LocationSettingsTarget.device,
      ),
    };
    _showMessage(
      message,
      action: SnackBarAction(
        label: l10n.driverLocationSettingsAction,
        onPressed: () => bloc.add(DriverLocationSettingsRequested(target)),
      ),
    );
  }

  /// Follows the open requests while online and stops when offline.
  void _syncRequests(DriverAvailabilityState state) {
    final requests = context.read<IncomingRequestBloc>();
    switch (state) {
      case DriverAvailabilityState(
        status: DriverAvailabilityStatus.online,
        :final driverId?,
        :final rideType?,
        :final position?,
      ):
        requests.add(
          IncomingRequestsWatched(
            OpenRideRequestsQuery(center: position, rideType: rideType),
            driverId,
          ),
        );
      case DriverAvailabilityState(status: DriverAvailabilityStatus.offline):
        requests.add(const IncomingRequestsStopped());
      default:
        break;
    }
  }

  /// Said once when a new request appears, not on every countdown tick.
  void _announceRequest(Ride ride) {
    final l10n = context.l10n;
    SemanticsService.sendAnnouncement(
      View.of(context),
      l10n.incomingRequestAnnouncement(
        ride.rideType.label(l10n),
        l10n.money(ride.fare.total),
      ),
      Directionality.of(context),
    );
  }

  /// Opens the trip and, once the driver leaves it, lets the next request in
  /// and refreshes the day's earnings.
  Future<void> _openTrip(String rideId) async {
    final requests = context.read<IncomingRequestBloc>();
    final earnings = context.read<EarningsBloc>();
    await context.push<void>(Routes.driverTrip(rideId));
    if (!mounted || requests.isClosed) return;
    requests.add(const IncomingRequestTripEnded());
    if (!earnings.isClosed) earnings.add(const EarningsRefreshRequested());
  }

  void _showNotice(IncomingRequestNotice notice) {
    final l10n = context.l10n;
    _showMessage(switch (notice) {
      IncomingRequestNotice.unavailable => l10n.incomingRequestUnavailable,
      IncomingRequestNotice.timedOut => l10n.incomingRequestTimedOut,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOffline = context.select<DriverAvailabilityBloc, bool>(
      (bloc) => !bloc.state.isOnline,
    );
    final hasRequest = context.select<IncomingRequestBloc, bool>(
      (bloc) => bloc.state.current != null,
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<DriverAvailabilityBloc, DriverAvailabilityState>(
          listenWhen: (previous, current) =>
              previous.locationProblem != current.locationProblem &&
              current.locationProblem != null,
          listener: (context, state) =>
              _showLocationProblem(state.locationProblem!),
        ),
        BlocListener<DriverAvailabilityBloc, DriverAvailabilityState>(
          listenWhen: (previous, current) =>
              previous.failure != current.failure && current.failure != null,
          listener: (context, state) => _showMessage(state.failure!.message),
        ),
        BlocListener<DriverAvailabilityBloc, DriverAvailabilityState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              (current.status == DriverAvailabilityStatus.online ||
                  current.status == DriverAvailabilityStatus.offline),
          listener: (context, state) => _syncRequests(state),
        ),
        BlocListener<IncomingRequestBloc, IncomingRequestState>(
          listenWhen: (previous, current) =>
              current.current != null &&
              previous.current?.id != current.current?.id,
          listener: (context, state) => _announceRequest(state.current!),
        ),
        BlocListener<IncomingRequestBloc, IncomingRequestState>(
          listenWhen: (previous, current) =>
              previous.acceptedRideId != current.acceptedRideId &&
              current.acceptedRideId != null,
          listener: (context, state) => _openTrip(state.acceptedRideId!),
        ),
        BlocListener<IncomingRequestBloc, IncomingRequestState>(
          listenWhen: (previous, current) =>
              previous.noticeId != current.noticeId && current.notice != null,
          listener: (context, state) => _showNotice(state.notice!),
        ),
        BlocListener<IncomingRequestBloc, IncomingRequestState>(
          listenWhen: (previous, current) =>
              previous.actionFailure != current.actionFailure &&
              current.actionFailure != null,
          listener: (context, state) =>
              _showMessage(state.actionFailure!.message),
        ),
        BlocListener<IncomingRequestBloc, IncomingRequestState>(
          listenWhen: (previous, current) =>
              previous.failure != current.failure && current.failure != null,
          listener: (context, state) => _showMessage(state.failure!.message),
        ),
        BlocListener<AuthBloc, AuthState>(
          listenWhen: (previous, current) =>
              previous.failure != current.failure && current.failure != null,
          listener: (context, state) => _showMessage(state.failure!.message),
        ),
      ],
      child: Scaffold(
        drawer: AccountMenuDrawer(
          entries: [
            AccountMenuEntry(
              icon: Icons.payments_outlined,
              label: context.l10n.menuEarnings,
              onTap: () => context.push(Routes.driverEarnings),
            ),
            AccountMenuEntry(
              icon: Icons.history,
              label: context.l10n.menuTripHistory,
              onTap: () => context.push(Routes.driverTrips),
            ),
          ],
        ),
        body: Stack(
          fit: StackFit.expand,
          children: [
            DriverMap(
              tileProvider: widget.tileProvider,
              bottomInset: _sheetInset,
            ),
            Positioned.fill(child: DriverOfflineVeil(visible: isOffline)),
            if (hasRequest)
              const Positioned.fill(child: IncomingRequestScrim()),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: DriverTopBar(),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: MeasureSize(
                onChange: (size) => _sheetInset.value = size.height,
                child: hasRequest
                    ? const IncomingRequestSheet()
                    : const DriverStatusSheet(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
