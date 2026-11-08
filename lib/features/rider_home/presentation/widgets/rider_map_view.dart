import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_sheet.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_event.dart';
import 'package:rydr/features/rider_home/presentation/bloc/location_state.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_bloc.dart';
import 'package:rydr/features/rider_home/presentation/bloc/nearby_drivers_event.dart';
import 'package:rydr/features/rider_home/presentation/widgets/location_status_chip.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_map.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_top_bar.dart';
import 'package:rydr/features/rider_home/presentation/widgets/where_to_sheet.dart';

/// The map with its floating controls, above the destination sheet.
class RiderMapView extends StatefulWidget {
  const RiderMapView({super.key, required this.period, this.tileProvider});

  final GreetingPeriod period;
  final TileProvider? tileProvider;

  @override
  State<RiderMapView> createState() => _RiderMapViewState();
}

class _RiderMapViewState extends State<RiderMapView> {
  static const double _tripZoom = 16;

  final MapController _controller = MapController();

  @override
  void initState() {
    super.initState();
    // A fix that arrived before this view mounted (demo mode) is missed by
    // the listener, so catch the drivers subscription up once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final anchor = context.read<LocationBloc>().state.anchor;
      final nearby = context.read<NearbyDriversBloc>();
      if (context.read<LocationBloc>().state.hasFix &&
          nearby.state.center != anchor) {
        nearby.add(NearbyDriversSubscriptionRequested(anchor));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onFirstFix(BuildContext context, LocationState state) {
    _controller.move(state.anchor.toLatLng(), AppConstants.mapInitialZoom);
    context.read<NearbyDriversBloc>().add(
      NearbyDriversSubscriptionRequested(state.anchor),
    );
  }

  /// Whether the pins moved enough to refit the camera. A pickup that merely
  /// follows GPS does not count, or the map would jump on every fix.
  static bool _tripChanged(BookingState previous, BookingState current) {
    if (previous.dropoff != current.dropoff) return true;
    if (previous.pickupSource != current.pickupSource) return true;
    return current.pickupSource == PickupSource.chosen &&
        previous.pickup != current.pickup;
  }

  /// Fits after the frame so the map has already been resized for the sheet
  /// that replaces the Where to sheet.
  void _fitTripAfterLayout(BuildContext context, BookingState state) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitTrip(state);
    });
  }

  /// Refits once the route arrives, so the whole line is in view.
  void _fitRouteAfterLayout(BuildContext context, RideOptionsState state) {
    final booking = context.read<BookingBloc>().state;
    final points = state.quote?.route.points ?? const <Coordinates>[];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fitTrip(booking, routePoints: points);
    });
  }

  void _fitTrip(
    BookingState state, {
    List<Coordinates> routePoints = const [],
  }) {
    final dropoff = state.dropoff;
    if (dropoff == null) {
      final chosen = state.pickupSource == PickupSource.chosen
          ? state.pickup?.coordinates
          : null;
      _controller.move(
        (chosen ?? context.read<LocationBloc>().state.anchor).toLatLng(),
        AppConstants.mapInitialZoom,
      );
      return;
    }
    final pickup = state.pickup;
    if (pickup == null) {
      _controller.move(dropoff.coordinates.toLatLng(), _tripZoom);
      return;
    }
    _controller.fitCamera(
      CameraFit.coordinates(
        coordinates: [
          pickup.coordinates.toLatLng(),
          dropoff.coordinates.toLatLng(),
          for (final point in routePoints) point.toLatLng(),
        ],
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSizes.fitTopInset,
          AppSpacing.xxl,
          // The map already ends where the sheet starts, apart from the
          // corner overlap, so only that plus a margin stays clear.
          AppRadius.sheet + AppSpacing.xl,
        ),
        maxZoom: _tripZoom,
      ),
    );
  }

  void _recenter(BuildContext context) {
    final state = context.read<LocationBloc>().state;
    if (!state.hasFix && state.showLocationOff) {
      context.read<LocationBloc>().add(const LocationPromptReopened());
      return;
    }
    _controller.move(state.anchor.toLatLng(), AppConstants.mapInitialZoom);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasTrip = context.select<BookingBloc, bool>(
      (bloc) => bloc.state.dropoff != null,
    );
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) => !previous.hasFix && current.hasFix,
          listener: _onFirstFix,
        ),
        BlocListener<BookingBloc, BookingState>(
          listenWhen: _tripChanged,
          listener: _fitTripAfterLayout,
        ),
        BlocListener<RideOptionsBloc, RideOptionsState>(
          listenWhen: (previous, current) =>
              current.quote != null &&
              previous.quote?.route != current.quote?.route,
          listener: _fitRouteAfterLayout,
        ),
      ],
      child: PopScope(
        canPop: !hasTrip,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) context.read<BookingBloc>().add(const BookingCleared());
        },
        child: Column(
          children: [
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Extends under the sheet so its rounded corners show map.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    bottom: -AppRadius.sheet,
                    child: RiderMap(
                      controller: _controller,
                      initialCenter: context.read<LocationBloc>().state.anchor,
                      tileProvider: widget.tileProvider,
                    ),
                  ),
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          children: [
                            RiderTopBar(),
                            SizedBox(height: AppSpacing.sm),
                            LocationStatusChip(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: AppSpacing.lg,
                    // Clears the attribution button in the map's bottom-right corner.
                    bottom: AppSizes.mapControl + AppSpacing.lg,
                    child: MapRoundButton(
                      icon: Icons.my_location,
                      iconColor: context.appColors.location,
                      tooltip: l10n.riderHomeRecenterTooltip,
                      onPressed: () => _recenter(context),
                    ),
                  ),
                ],
              ),
            ),
            if (hasTrip)
              const TripSummarySheet()
            else
              WhereToSheet(period: widget.period),
          ],
        ),
      ),
    );
  }
}
