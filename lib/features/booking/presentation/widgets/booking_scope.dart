import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_event.dart';

/// Provides the trip draft, its ride options, checkout and the saved places to
/// everything in the rider area, so the home screen, search and map pick
/// share one trip. Signing out leaves the area, which closes these blocs.
class BookingScope extends StatelessWidget {
  const BookingScope({super.key, required this.child});

  final Widget child;

  static RideOptionsTripChanged _tripOf(BookingState state) =>
      RideOptionsTripChanged(
        pickup: state.pickup?.coordinates,
        dropoff: state.dropoff?.coordinates,
        pickupFollowsGps: state.pickupSource == PickupSource.currentLocation,
      );

  static void _onCheckoutChanged(BuildContext context, CheckoutState state) {
    switch (state.submitStatus) {
      case CheckoutSubmitStatus.success:
        final ride = state.requestedRide;
        if (ride == null) return;
        context.push(Routes.riderRide(ride.id));
        // The trip is booked: home goes back to Where to, so Back from the
        // ride cannot confirm the same trip twice.
        context.read<BookingBloc>().add(const BookingCleared());
        context.read<CheckoutBloc>().add(const CheckoutReset());
      case CheckoutSubmitStatus.failure:
        final failure = state.failure;
        if (failure == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.message)));
      case CheckoutSubmitStatus.idle || CheckoutSubmitStatus.submitting:
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<BookingBloc>()),
        // Hears trips only through the listener below; BookingBloc starts
        // empty here, so there is nothing to replay.
        BlocProvider(create: (_) => sl<RideOptionsBloc>()),
        BlocProvider(
          create: (_) => sl<CheckoutBloc>()..add(const CheckoutStarted()),
        ),
        BlocProvider(
          create: (_) =>
              sl<PlaceShortcutsBloc>()
                ..add(const PlaceShortcutsSubscriptionRequested()),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<BookingBloc, BookingState>(
            listenWhen: (previous, current) =>
                previous.failure != current.failure && current.failure != null,
            listener: (context, state) => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.failure!.message))),
          ),
          BlocListener<BookingBloc, BookingState>(
            listenWhen: (previous, current) =>
                previous.pickup?.coordinates != current.pickup?.coordinates ||
                previous.pickupSource != current.pickupSource ||
                previous.dropoff?.coordinates != current.dropoff?.coordinates,
            listener: (context, state) =>
                context.read<RideOptionsBloc>().add(_tripOf(state)),
          ),
          // Lives here, not on the confirm button, so a ride still opens when
          // the trip sheet is gone by the time it is created (Back mid-submit).
          BlocListener<CheckoutBloc, CheckoutState>(
            listenWhen: (previous, current) =>
                previous.submitStatus != current.submitStatus,
            listener: _onCheckoutChanged,
          ),
        ],
        child: child,
      ),
    );
  }
}
