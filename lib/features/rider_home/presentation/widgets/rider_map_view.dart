import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/draggable_sheet_extensions.dart';
import 'package:rydr/core/widgets/measure_size.dart';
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
import 'package:rydr/features/rider_home/presentation/widgets/rider_map.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_recenter_button.dart';
import 'package:rydr/features/rider_home/presentation/widgets/rider_top_overlay.dart';
import 'package:rydr/features/rider_home/presentation/widgets/trip_camera.dart';
import 'package:rydr/features/rider_home/presentation/widgets/where_to_sheet.dart';

/// A full-screen map with its floating controls, under the destination sheet
/// (or the trip sheet, once a drop-off is chosen). The camera keeps the
/// action in the part of the map the sheet and the top controls leave free.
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
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();

  /// Pixel height of the sheet that is showing, for the controls that follow
  /// its top edge.
  final ValueNotifier<double> _sheetInset = ValueNotifier<double>(0);

  double _mapHeight = 0;
  double? _topOverlayHeight;
  double? _whereToHeight;
  double? _collapsedHeight;
  bool _hasTrip = false;
  bool _anchored = false;
  bool _fitScheduled = false;

  @override
  void initState() {
    super.initState();
    _sheetController.addListener(_syncInsetSafely);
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
    _sheetController.dispose();
    _sheetInset.dispose();
    _controller.dispose();
    super.dispose();
  }

  double get _collapsedOrFallback =>
      _collapsedHeight ?? AppSizes.tripSheetCollapsedFallback * _mapHeight;

  void _syncInset() {
    if (!mounted) return;
    _sheetInset.value = _hasTrip
        ? (_sheetController.isAttached && _sheetController.pixels.isFinite
              ? _sheetController.pixels
              : _collapsedOrFallback)
        : (_whereToHeight ?? 0);
  }

  /// The sheet controller also notifies while the sheet lays out, when
  /// listeners of the inset must not rebuild yet.
  void _syncInsetSafely() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _syncInset());
    } else {
      _syncInset();
    }
  }

  void _onFirstFix(BuildContext context, LocationState state) {
    _moveIntoView(state.anchor, AppConstants.mapInitialZoom);
    context.read<NearbyDriversBloc>().add(
      NearbyDriversSubscriptionRequested(state.anchor),
    );
  }

  void _onTopOverlayMeasured(Size size) {
    if (!mounted) return;
    setState(() => _topOverlayHeight = size.height);
    if (_hasTrip) {
      _scheduleFit();
    } else {
      _anchorOnce();
    }
  }

  /// Puts the rider's position in the free band the first time both the top
  /// controls and the sheet are measured.
  void _anchorOnce() {
    if (_anchored || _topOverlayHeight == null || _whereToHeight == null) {
      return;
    }
    _anchored = true;
    _moveIntoView(
      context.read<LocationBloc>().state.anchor,
      AppConstants.mapInitialZoom,
    );
  }

  void _onWhereToMeasured(Size size) {
    if (!mounted) return;
    _whereToHeight = size.height;
    _syncInset();
    if (!_hasTrip) _anchorOnce();
  }

  void _onCollapsedHeightChanged(double height) {
    if (!mounted) return;
    setState(() => _collapsedHeight = height);
    _syncInset();
    if (_hasTrip) _scheduleFit();
  }

  void _collapseSheet() {
    final collapsed = _collapsedHeight;
    if (collapsed == null || !_sheetController.isAttached) return;
    if (_sheetController.pixels <= collapsed + 1) return;
    _sheetController.moveTo(context, _sheetController.pixelsToSize(collapsed));
  }

  EdgeInsets _fitPadding() => TripCamera.padding(
    mapHeight: _mapHeight,
    topOverlay: _topOverlayHeight ?? AppSizes.fitTopInset,
    sheetHeight: _hasTrip ? _collapsedOrFallback : (_whereToHeight ?? 0),
  );

  void _moveIntoView(Coordinates target, double zoom) =>
      TripCamera.moveIntoView(
        _controller,
        _fitPadding(),
        target,
        zoom,
      );

  /// Fits once, after the frame, so the map and the sheet have their final
  /// sizes. Several triggers in one frame share one fit.
  void _scheduleFit() {
    if (_fitScheduled) return;
    _fitScheduled = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _fitScheduled = false;
        if (mounted) _fitTrip();
      })
      ..scheduleFrame();
  }

  void _fitTrip() {
    final state = context.read<BookingBloc>().state;
    final dropoff = state.dropoff;
    if (dropoff == null) {
      final chosen = state.pickupSource == PickupSource.chosen
          ? state.pickup?.coordinates
          : null;
      _moveIntoView(
        chosen ?? context.read<LocationBloc>().state.anchor,
        AppConstants.mapInitialZoom,
      );
      return;
    }
    final pickup = state.pickup;
    if (pickup == null) {
      _moveIntoView(dropoff.coordinates, _tripZoom);
      return;
    }
    final routePoints =
        context.read<RideOptionsBloc>().state.quote?.route.points ??
        const <Coordinates>[];
    TripCamera.fit(_controller, _fitPadding(), [
      pickup.coordinates,
      dropoff.coordinates,
      ...routePoints,
    ], _tripZoom);
  }

  void _recenter(BuildContext context) {
    final state = context.read<LocationBloc>().state;
    if (!state.hasFix && state.showLocationOff) {
      context.read<LocationBloc>().add(const LocationPromptReopened());
      return;
    }
    _moveIntoView(state.anchor, AppConstants.mapInitialZoom);
  }

  void _onBack(bool didPop) {
    if (didPop) return;
    final collapsed = _collapsedHeight ?? 0;
    if (_sheetController.isAttached &&
        _sheetController.pixels > collapsed + 1) {
      _collapseSheet();
    } else {
      context.read<BookingBloc>().add(const BookingCleared());
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTrip = context.select<BookingBloc, bool>(
      (bloc) => bloc.state.dropoff != null,
    );
    if (hasTrip != _hasTrip) {
      _hasTrip = hasTrip;
      WidgetsBinding.instance.addPostFrameCallback((_) => _syncInset());
    }
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationBloc, LocationState>(
          listenWhen: (previous, current) => !previous.hasFix && current.hasFix,
          listener: _onFirstFix,
        ),
        BlocListener<BookingBloc, BookingState>(
          listenWhen: TripCamera.pinsMoved,
          listener: (context, state) {
            _collapseSheet();
            _scheduleFit();
          },
        ),
        BlocListener<RideOptionsBloc, RideOptionsState>(
          listenWhen: (previous, current) =>
              current.quote != null &&
              previous.quote?.route != current.quote?.route,
          listener: (context, state) => _scheduleFit(),
        ),
      ],
      child: PopScope(
        canPop: !hasTrip,
        onPopInvokedWithResult: (didPop, _) => _onBack(didPop),
        child: LayoutBuilder(
          builder: (context, constraints) {
            _mapHeight = constraints.maxHeight;
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: RiderMap(
                    controller: _controller,
                    initialCenter: context.read<LocationBloc>().state.anchor,
                    tileProvider: widget.tileProvider,
                    bottomInset: _sheetInset,
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: MeasureSize(
                    onChange: _onTopOverlayMeasured,
                    child: const RiderTopOverlay(),
                  ),
                ),
                ValueListenableBuilder<double>(
                  valueListenable: _sheetInset,
                  builder: (context, inset, _) => RiderRecenterButton(
                    sheetInset: inset,
                    freeHeight:
                        _mapHeight -
                        (_topOverlayHeight ?? AppSizes.fitTopInset),
                    onPressed: () => _recenter(context),
                  ),
                ),
                if (hasTrip)
                  TripSummarySheet(
                    controller: _sheetController,
                    topReserved:
                        (_topOverlayHeight ?? AppSizes.fitTopInset) +
                        AppSizes.mapControl +
                        AppSpacing.sm,
                    onCollapsedHeightChanged: _onCollapsedHeightChanged,
                  )
                else
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: MeasureSize(
                      onChange: _onWhereToMeasured,
                      child: WhereToSheet(period: widget.period),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
