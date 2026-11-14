import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/measure_size.dart';
import 'package:rydr/features/driver/domain/entities/driver_location.dart';
import 'package:rydr/features/profile/domain/entities/driver_public_profile.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/driver_tracking_state.dart';
import 'package:rydr/features/ride/presentation/widgets/driver_assigned_sheet.dart';
import 'package:rydr/features/ride/presentation/widgets/ride_status_banner.dart';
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
  bool _sheetMeasured = false;

  @override
  void dispose() {
    _sheetInset.dispose();
    super.dispose();
  }

  void _onSheetMeasured(Size size) {
    if (!mounted) return;
    _sheetInset.value = size.height;
    if (!_sheetMeasured) setState(() => _sheetMeasured = true);
  }

  void _onBannerMeasured(Size size) {
    if (!mounted) return;
    setState(() => _bannerHeight = size.height + AppSpacing.md);
  }

  @override
  Widget build(BuildContext context) {
    final ride = widget.ride;
    final pickupName = ride.pickup.name.isEmpty
        ? context.l10n.placeSearchCurrentLocation
        : ride.pickup.name;
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        fit: StackFit.expand,
        children: [
          BlocSelector<
            DriverTrackingBloc,
            DriverTrackingState,
            DriverLocation?
          >(
            selector: (state) => state.location,
            builder: (context, location) => TripMap(
              route: ride.route.points,
              pickup: ride.pickup.coordinates,
              dropoff: ride.dropoff.coordinates,
              carPosition: location?.position,
              carBearing: location?.bearing ?? 0,
              fitKey: (location != null, _sheetMeasured, _bannerHeight > 0),
              bottomInset: _sheetInset,
              topInset: _bannerHeight,
              tileProvider: widget.tileProvider,
            ),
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
                        (Duration?, bool)
                      >(
                        selector: (state) =>
                            (state.pickupEta, state.locationFailure != null),
                        builder: (context, arrival) => RideStatusBanner(
                          status: ride.status,
                          pickupName: pickupName,
                          eta: arrival.$2 ? null : arrival.$1,
                          locationUnavailable: arrival.$2,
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
                    (DriverProfileStatus, DriverPublicProfile?)
                  >(
                    selector: (state) => (state.profileStatus, state.profile),
                    builder: (context, card) => DriverAssignedSheet(
                      profileStatus: card.$1,
                      profile: card.$2,
                      pickup: ride.pickup,
                      dropoff: ride.dropoff,
                      maxHeight:
                          constraints.maxHeight *
                          AppSizes.tripSheetCollapsedMax,
                      onCancel: widget.onCancel,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
