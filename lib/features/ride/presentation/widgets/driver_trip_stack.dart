import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/widgets/measure_size.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/domain/entities/trip_phase.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_trip_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_at_pickup_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_on_trip_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_to_pickup_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_trip_status_pill.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_map.dart';

/// Lays the map, the status pill and the sheet of the current step over each
/// other and tells the map how much of its edges they cover. Needs a
/// [DriverTrackingBloc] and a [DriverTripBloc] above it.
class DriverTripStack extends StatefulWidget {
  const DriverTripStack({super.key, required this.ride, this.tileProvider});

  final Ride ride;
  final TileProvider? tileProvider;

  @override
  State<DriverTripStack> createState() => _DriverTripStackState();
}

class _DriverTripStackState extends State<DriverTripStack> {
  final ValueNotifier<double> _sheetInset = ValueNotifier<double>(0);
  double _pillHeight = 0;
  int _sheetBucket = 0;

  @override
  void dispose() {
    _sheetInset.dispose();
    super.dispose();
  }

  void _onSheetMeasured(Size size) {
    if (!mounted) return;
    _sheetInset.value = size.height;
    final bucket = _bucket(size.height);
    if (bucket != _sheetBucket) setState(() => _sheetBucket = bucket);
  }

  void _onPillMeasured(Size size) {
    if (!mounted) return;
    setState(() => _pillHeight = size.height);
  }

  /// Sizes in steps of a few pixels, so the camera refits when the sheet or
  /// pill really changes and not on a rounding wobble.
  static int _bucket(double height) => (height / 8).round() + 1;

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final status = ride.status;
    final heading =
        status == RideStatus.accepted || status == RideStatus.driverArriving;
    final pillBottom = _pillHeight > 0
        ? MediaQuery.paddingOf(context).top + AppSpacing.md + _pillHeight
        : 0.0;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          BlocSelector<
            DriverTrackingBloc,
            DriverTrackingState,
            (DriverLocation?, TripRoute?)
          >(
            selector: (state) => (state.location, state.approach),
            builder: (context, tracking) {
              final (location, approach) = tracking;
              final drawn = heading ? approach : null;
              return TripMap(
                route: heading ? null : ride.route.points,
                approach: drawn?.points,
                pickup: ride.pickup.coordinates,
                dropoff: ride.dropoff.coordinates,
                carPosition: location?.position,
                carBearing: location?.bearing ?? 0,
                fitRoute: !heading,
                fitKey: (
                  TripPhase.of(status),
                  location != null,
                  drawn != null,
                  _sheetBucket,
                  _bucket(_pillHeight),
                ),
                bottomInset: _sheetInset,
                topInset: pillBottom,
                tileProvider: widget.tileProvider,
              );
            },
          ),
          Align(
            alignment: Alignment.topCenter,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: MeasureSize(
                  onChange: _onPillMeasured,
                  child: DriverTripStatusPill(status: status),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: MeasureSize(
              onChange: _onSheetMeasured,
              child:
                  BlocSelector<
                    DriverTrackingBloc,
                    DriverTrackingState,
                    (RouteProgress?, RouteProgress?)
                  >(
                    selector: (state) {
                      final lost = state.locationFailure != null;
                      return (
                        lost ? null : state.toPickup,
                        lost ? null : state.toDropoff,
                      );
                    },
                    builder: (context, progress) {
                      final maxHeight =
                          constraints.maxHeight *
                          AppSizes.tripSheetCollapsedMax;
                      final submitting = context.select<DriverTripBloc, bool>(
                        (bloc) =>
                            bloc.state.action == RideActionStatus.submitting,
                      );
                      final actionFailureId = context
                          .select<DriverTripBloc, int>(
                            (bloc) => bloc.state.actionFailureId,
                          );
                      final headingFailed = context
                          .select<DriverTripBloc, bool>(
                            (bloc) =>
                                bloc.state.action == RideActionStatus.failure &&
                                status == RideStatus.accepted,
                          );
                      return switch (status) {
                        RideStatus.driverArrived => DriverAtPickupSheet(
                          ride: ride,
                          submitting: submitting,
                          maxHeight: maxHeight,
                          actionFailureId: actionFailureId,
                        ),
                        RideStatus.inProgress => DriverOnTripSheet(
                          ride: ride,
                          progress: progress.$2,
                          submitting: submitting,
                          maxHeight: maxHeight,
                        ),
                        _ => DriverToPickupSheet(
                          ride: ride,
                          toPickup: progress.$1,
                          submitting: submitting,
                          headingFailed: headingFailed,
                          maxHeight: maxHeight,
                        ),
                      };
                    },
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
