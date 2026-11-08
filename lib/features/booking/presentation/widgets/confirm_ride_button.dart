import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/ride_options_state.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';

/// "Confirm Economy · Rs 520". Enabled once the fares are in. Requesting the
/// ride comes with the matching milestone, so for now it only says so.
class ConfirmRideButton extends StatelessWidget {
  const ConfirmRideButton({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<RideOptionsBloc, RideOptionsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.quote != current.quote ||
          previous.selectedType != current.selectedType,
      builder: (context, state) {
        final option = state.status == RideOptionsStatus.success
            ? state.selectedOption
            : null;
        return AppButton(
          label: option == null
              ? l10n.rideOptionsConfirmIdle
              : l10n.rideOptionsConfirm(
                  option.type.label(l10n),
                  l10n.money(option.fare.total),
                ),
          onPressed: option == null
              ? null
              : () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.rideOptionsConfirmComingNext)),
                ),
        );
      },
    );
  }
}
