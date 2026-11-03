import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/pick_on_map_event.dart';
import 'package:rydr/features/booking/presentation/widgets/pick_on_map_view.dart';

/// Pick a place by dragging the map under a fixed pin. Pops with the chosen
/// [Place], or with null when the rider goes back.
class PickOnMapPage extends StatelessWidget {
  const PickOnMapPage({super.key, required this.target});

  final PlaceTarget target;

  @override
  Widget build(BuildContext context) {
    final booking = context.read<BookingBloc>().state;
    final start = booking.initialPinFor(target);
    return BlocProvider(
      create: (_) => sl<PickOnMapBloc>()..add(PickOnMapCenterChanged(start)),
      child: PickOnMapView(
        target: target,
        initialCenter: start,
        currentPosition: booking.currentPosition,
        distanceOrigin: target == PlaceTarget.dropoff
            ? booking.pickup?.coordinates
            : null,
      ),
    );
  }
}
