import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/services/place_query.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/widgets/place_results_section.dart';
import 'package:rydr/features/booking/presentation/widgets/place_shortcut_chips.dart';
import 'package:rydr/features/booking/presentation/widgets/recent_places_section.dart';
import 'package:rydr/features/booking/presentation/widgets/route_fields_card.dart';
import 'package:rydr/features/booking/presentation/widgets/use_current_location_tile.dart';

/// Pickup and drop-off fields with live results. Choosing a place writes it
/// into the shared [BookingBloc]; the screen closes once the trip has both
/// ends (or right away for Home and Work).
class PlaceSearchView extends StatefulWidget {
  const PlaceSearchView({super.key, required this.target});

  final PlaceTarget target;

  @override
  State<PlaceSearchView> createState() => _PlaceSearchViewState();
}

class _PlaceSearchViewState extends State<PlaceSearchView> {
  final _pickupController = TextEditingController();
  final _dropoffController = TextEditingController();
  final _pickupFocus = FocusNode();
  final _dropoffFocus = FocusNode();

  late PlaceTarget _active = widget.target;
  bool _pickupIsCurrentLocation = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _pickupFocus.addListener(() {
      if (_pickupFocus.hasFocus) _activate(PlaceTarget.pickup);
    });
    _dropoffFocus.addListener(() {
      if (_dropoffFocus.hasFocus) _activate(_dropoffField);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final booking = context.read<BookingBloc>().state;
    // Without a fix there is no current location to name, so the field stays
    // empty and shows its hint.
    _pickupIsCurrentLocation =
        booking.pickupSource == PickupSource.currentLocation &&
        booking.pickup != null;
    _pickupController.text = _pickupIsCurrentLocation
        ? context.l10n.placeSearchCurrentLocation
        : booking.pickup?.name ?? '';
    if (_showsRoute) _dropoffController.text = booking.dropoff?.name ?? '';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusFor(_active).requestFocus();
    });
  }

  @override
  void dispose() {
    _pickupController.dispose();
    _dropoffController.dispose();
    _pickupFocus.dispose();
    _dropoffFocus.dispose();
    super.dispose();
  }

  bool get _showsRoute =>
      widget.target == PlaceTarget.pickup ||
      widget.target == PlaceTarget.dropoff;

  /// The target of the second field: drop-off, or Home/Work when choosing one.
  PlaceTarget get _dropoffField =>
      _showsRoute ? PlaceTarget.dropoff : widget.target;

  TextEditingController _controllerFor(PlaceTarget field) =>
      field == PlaceTarget.pickup ? _pickupController : _dropoffController;

  FocusNode _focusFor(PlaceTarget field) =>
      field == PlaceTarget.pickup ? _pickupFocus : _dropoffFocus;

  /// What the rider typed in [field]; the current-location label is not a
  /// query.
  String _queryFor(PlaceTarget field) =>
      field == PlaceTarget.pickup && _pickupIsCurrentLocation
      ? ''
      : _controllerFor(field).text;

  void _search(PlaceTarget field) {
    final near = context.read<BookingBloc>().state.searchOrigin;
    context.read<PlaceSearchBloc>().add(
      PlaceSearchQueryChanged(_queryFor(field), near: near),
    );
  }

  void _activate(PlaceTarget field) {
    if (_active != field) setState(() => _active = field);
    if (field == PlaceTarget.pickup && _pickupIsCurrentLocation) {
      _pickupController.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _pickupController.text.length,
      );
    }
    _search(field);
  }

  void _onChanged(PlaceTarget field, String text) {
    if (field == PlaceTarget.pickup) _pickupIsCurrentLocation = false;
    setState(() => _active = field);
    _search(field);
  }

  void _onClear(PlaceTarget field) {
    if (field == PlaceTarget.pickup) _pickupIsCurrentLocation = false;
    _controllerFor(field).clear();
    setState(() => _active = field);
    _focusFor(field).requestFocus();
    _search(field);
  }

  void _choose(Place place) {
    final booking = context.read<BookingBloc>();
    final field = _active;
    final completes = booking.state.completesWith(field);
    booking.add(BookingPlaceChosen(field, place));
    if (field == PlaceTarget.pickup) _pickupIsCurrentLocation = false;
    if (field == PlaceTarget.pickup || field == PlaceTarget.dropoff) {
      _controllerFor(field).text = place.name;
    }
    if (!_showsRoute || completes) {
      context.pop();
      return;
    }
    final missing = field == PlaceTarget.dropoff
        ? PlaceTarget.pickup
        : PlaceTarget.dropoff;
    setState(() => _active = missing);
    _focusFor(missing).requestFocus();
    _search(missing);
  }

  void _useCurrentLocation() {
    final booking = context.read<BookingBloc>();
    final completes = booking.state.completesWith(PlaceTarget.pickup);
    booking.add(const BookingPickupReset());
    _pickupIsCurrentLocation = true;
    _pickupController.text = context.l10n.placeSearchCurrentLocation;
    if (completes) {
      context.pop();
      return;
    }
    setState(() => _active = PlaceTarget.dropoff);
    _dropoffFocus.requestFocus();
    _search(PlaceTarget.dropoff);
  }

  Future<void> _chooseOnMap() async {
    final place = await context.push<Place>(
      Routes.riderPickOnMap(_active.pathSegment),
    );
    if (place != null && mounted) _choose(place);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = context.watch<BookingBloc>().state;
    final searchable = PlaceQuery.isSearchable(_queryFor(_active));
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg + AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg + AppSpacing.xs,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton.outlined(
                    tooltip: l10n.placeSearchBack,
                    onPressed: context.pop,
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: RouteFieldsCard(
                      target: widget.target,
                      pickupController: _pickupController,
                      pickupFocus: _pickupFocus,
                      dropoffController: _dropoffController,
                      dropoffFocus: _dropoffFocus,
                      pickupIsCurrentLocation: _pickupIsCurrentLocation,
                      onChanged: _onChanged,
                      onClear: _onClear,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PlaceShortcutChips(
                showSavedPlaces: _showsRoute,
                onPlaceChosen: _choose,
                onChooseOnMap: _chooseOnMap,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: searchable
                    ? PlaceResultsSection(
                        origin: booking.searchOrigin,
                        onSelected: _choose,
                      )
                    : ListView(
                        padding: EdgeInsets.zero,
                        children: [
                          if (_active == PlaceTarget.pickup &&
                              booking.currentPosition != null)
                            UseCurrentLocationTile(
                              onTap: _useCurrentLocation,
                            ),
                          RecentPlacesSection(
                            origin: booking.searchOrigin,
                            onSelected: _choose,
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
