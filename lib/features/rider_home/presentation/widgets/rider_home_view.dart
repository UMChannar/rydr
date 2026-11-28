import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_state.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/widgets/location_permission_view.dart';
import 'package:rydr/features/rider_home/presentation/widgets/permission_prompt_mode.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_home_loading_view.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_map_view.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_drawer.dart';
import 'package:rydr/features/profile/presentation/widgets/account_menu_entry.dart';

/// Picks the screen for the current location state and re-checks the
/// permission whenever the app returns from the background.
class RiderHomeView extends StatefulWidget {
  const RiderHomeView({super.key, required this.period, this.tileProvider});

  final GreetingPeriod period;

  /// Null uses the default network tiles. Tests pass an offline provider.
  final TileProvider? tileProvider;

  @override
  State<RiderHomeView> createState() => _RiderHomeViewState();
}

class _RiderHomeViewState extends State<RiderHomeView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted) {
          context.read<LocationBloc>().add(const LocationCheckRequested());
        }
      },
    );
    // A fix that arrived before this view mounted (demo mode) is missed by
    // the listener below, so hand it to the trip draft once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final position = context.read<LocationBloc>().state.position;
      if (position != null) {
        context.read<BookingBloc>().add(
          BookingCurrentPositionChanged(position),
        );
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _showMessage(String message) =>
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

  @override
  Widget build(BuildContext context) {
    final mode = context.select<LocationBloc, LocationScreenMode>(
      (bloc) => bloc.state.screenMode,
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              previous.settingsFailure != current.settingsFailure &&
              current.settingsFailure != null,
          listener: (context, state) =>
              _showMessage(context.l10n.locationSettingsOpenFailed),
        ),
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) =>
              current.position != null && previous.position != current.position,
          listener: (context, state) => context.read<BookingBloc>().add(
            BookingCurrentPositionChanged(state.position!),
          ),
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
              icon: Icons.insights_outlined,
              label: context.l10n.menuRiderDashboard,
              onTap: () => context.push(Routes.riderDashboard),
            ),
          ],
        ),
        body: switch (mode) {
          LocationScreenMode.loading => const RiderHomeLoadingView(),
          LocationScreenMode.failure => ErrorView(
            message: context.l10n.locationErrorMessage,
            onRetry: () => context.read<LocationBloc>().add(
              const LocationCheckRequested(),
            ),
          ),
          LocationScreenMode.askPermission => const LocationPermissionView(
            mode: PermissionPromptMode.ask,
          ),
          LocationScreenMode.permissionBlocked => const LocationPermissionView(
            mode: PermissionPromptMode.blocked,
          ),
          LocationScreenMode.servicesOff => const LocationPermissionView(
            mode: PermissionPromptMode.servicesOff,
          ),
          LocationScreenMode.map => RiderMapView(
            period: widget.period,
            tileProvider: widget.tileProvider,
          ),
        },
      ),
    );
  }
}
