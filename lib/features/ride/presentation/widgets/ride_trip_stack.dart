import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/measure_size.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/features/ride/domain/entities/route_progress.dart';
import 'package:rydr/features/ride/domain/entities/trip_phase.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/bloc/trip_actions_cubit.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_arrived_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_assigned_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_completed_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_share_message.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_status_banner.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_in_progress_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/trip_map.dart';

/// Lays the map, the banner and the sheet over each other and tells the map
/// how much of its edges they cover.
class RideTripStack extends StatefulWidget {
  const RideTripStack({
    super.key,
    required this.ride,
    required this.onCancel,
    this.tileProvider,
  });

  final Ride ride;
  final VoidCallback? onCancel;
  final TileProvider? tileProvider;

  @override
  State<RideTripStack> createState() => _RideTripStackState();
}

class _RideTripStackState extends State<RideTripStack> {
  final ValueNotifier<double> _sheetInset = ValueNotifier<double>(0);
  double _bannerHeight = 0;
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

  void _onBannerMeasured(Size size) {
    if (!mounted) return;
    setState(() => _bannerHeight = size.height);
  }

  /// Sizes in steps of a few pixels, so the camera refits when the sheet or
  /// banner really changes and not on a rounding wobble.
  static int _bucket(double height) => (height / 8).round() + 1;

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final pickupName = ride.pickup.name.isEmpty
        ? context.l10n.placeSearchCurrentLocation
        : ride.pickup.name;
    final bannerBottom = _bannerHeight > 0
        ? MediaQuery.paddingOf(context).top + AppSpacing.md + _bannerHeight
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
              final drawn = switch (ride.status) {
                RideStatus.accepted || RideStatus.driverArriving => approach,
                _ => null,
              };
              return TripMap(
                route: ride.route.points,
                approach: drawn?.points,
                pickup: ride.pickup.coordinates,
                dropoff: ride.dropoff.coordinates,
                carPosition: location?.position,
                carBearing: location?.bearing ?? 0,
                fitRoute: switch (TripPhase.of(ride.status)) {
                  TripPhase.trip || TripPhase.ended => true,
                  _ => false,
                },
                fitKey: (
                  TripPhase.of(ride.status),
                  location != null,
                  drawn != null,
                  _sheetBucket,
                  _bucket(_bannerHeight),
                ),
                bottomInset: _sheetInset,
                topInset: bannerBottom,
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
                  onChange: _onBannerMeasured,
                  child:
                      BlocSelector<
                        DriverTrackingBloc,
                        DriverTrackingState,
                        (Duration?, bool, DriverPublicProfile?)
                      >(
                        selector: (state) => (
                          state.pickupEta,
                          state.locationFailure != null,
                          state.profile,
                        ),
                        builder: (context, arrival) => RideStatusBanner(
                          status: ride.status,
                          pickupName: pickupName,
                          dropoffName: ride.dropoff.name,
                          profile: arrival.$3,
                          eta: arrival.$2 ? null : arrival.$1,
                          locationUnavailable: arrival.$2,
                          onSos: () =>
                              context.read<TripActionsCubit>().callEmergency(),
                        ),
                      ),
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
                    (
                      DriverProfileStatus,
                      DriverPublicProfile?,
                      RouteProgress?,
                    )
                  >(
                    selector: (state) => (
                      state.profileStatus,
                      state.profile,
                      state.locationFailure != null ? null : state.toDropoff,
                    ),
                    builder: (context, card) {
                      final maxHeight =
                          constraints.maxHeight *
                          AppSizes.tripSheetCollapsedMax;
                      final shareText = context.l10n.rideShareText(
                        pickupName: pickupName,
                        dropoffName: ride.dropoff.name,
                        driver: card.$2,
                      );
                      return switch (ride.status) {
                        RideStatus.driverArrived => DriverArrivedSheet(
                          profileStatus: card.$1,
                          profile: card.$2,
                          arrivedAt: ride.arrivedAt,
                          maxHeight: maxHeight,
                          onCancel: widget.onCancel,
                        ),
                        RideStatus.inProgress => TripInProgressSheet(
                          dropoffName: ride.dropoff.name,
                          progress: card.$3,
                          profileStatus: card.$1,
                          profile: card.$2,
                          shareText: shareText,
                          maxHeight: maxHeight,
                        ),
                        RideStatus.completed => RideCompletedSheet(
                          ride: ride,
                          maxHeight: maxHeight,
                        ),
                        _ => DriverAssignedSheet(
                          profileStatus: card.$1,
                          profile: card.$2,
                          pickup: ride.pickup,
                          dropoff: ride.dropoff,
                          shareText: shareText,
                          maxHeight: maxHeight,
                          onCancel: widget.onCancel,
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
