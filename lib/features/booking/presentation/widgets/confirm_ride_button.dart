import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';

/// "Confirm Economy · Rs 520". Enabled only while the fares on screen are
/// current (not while a new quote loads), and shows a spinner while the ride
/// is requested. A created ride opens the ride screen; a failure snackbars.
class ConfirmRideButton extends StatelessWidget {
  const ConfirmRideButton({super.key});

  static void _confirm(BuildContext context, RideOptionsState options) {
    final trip = context.read<BookingBloc>().state;
    final pickup = trip.pickup;
    final dropoff = trip.dropoff;
    final option = options.selectedOption;
    final quote = options.quote;
    if (pickup == null || dropoff == null || option == null || quote == null) {
      return;
    }
    context.read<CheckoutBloc>().add(
      CheckoutConfirmed(
        pickup: pickup,
        dropoff: dropoff,
        option: option,
        route: quote.route,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<CheckoutBloc, CheckoutState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus,
      listener: (context, state) {
        switch (state.submitStatus) {
          case CheckoutSubmitStatus.success:
            final ride = state.requestedRide;
            if (ride != null) context.push(Routes.riderRide(ride.id));
          case CheckoutSubmitStatus.failure:
            final failure = state.failure;
            if (failure == null) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(failure.message)));
          case CheckoutSubmitStatus.idle || CheckoutSubmitStatus.submitting:
            return;
        }
      },
      child: BlocBuilder<RideOptionsBloc, RideOptionsState>(
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.quote != current.quote ||
            previous.selectedType != current.selectedType,
        builder: (context, options) {
          // A quote that is refreshing has status loading, so a stale fare
          // can never be confirmed.
          final option = options.status == RideOptionsStatus.success
              ? options.selectedOption
              : null;
          return BlocSelector<CheckoutBloc, CheckoutState, bool>(
            selector: (state) => state.isSubmitting,
            builder: (context, isSubmitting) => AppButton(
              label: option == null
                  ? l10n.rideOptionsConfirmIdle
                  : l10n.rideOptionsConfirm(
                      option.type.label(l10n),
                      l10n.money(option.fare.total),
                    ),
              isLoading: isSubmitting,
              onPressed: option == null
                  ? null
                  : () => _confirm(context, options),
            ),
          );
        },
      ),
    );
  }
}
