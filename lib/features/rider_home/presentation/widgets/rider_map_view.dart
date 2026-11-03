import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:rydr/core/constants/app_constants.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/coordinates_lat_lng.dart';
import 'package:rydr/core/widgets/map_round_button.dart';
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
    return BlocListener<LocationBloc, LocationState>(
      listenWhen: (previous, current) => !previous.hasFix && current.hasFix,
      listener: _onFirstFix,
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
          WhereToSheet(period: widget.period),
        ],
      ),
    );
  }
}
