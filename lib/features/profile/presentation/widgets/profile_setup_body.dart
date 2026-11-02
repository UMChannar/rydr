import 'package:flutter/material.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_personal_step.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_vehicle_step.dart';
import 'package:rydr/features/profile/presentation/widgets/rider_profile_form.dart';

/// Picks the form for the user's role and step.
class ProfileSetupBody extends StatelessWidget {
  const ProfileSetupBody({
    super.key,
    required this.state,
    required this.phoneNumber,
  });

  final ProfileFormState state;
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    if (state.status == ProfileFormStatus.initial) {
      return const SizedBox.shrink(key: ValueKey('blank'));
    }
    return switch (state.draft.role) {
      UserRole.rider => RiderProfileForm(
        key: const ValueKey('rider'),
        state: state,
        phoneNumber: phoneNumber,
      ),
      UserRole.driver => switch (state.step) {
        ProfileFormStep.personal => DriverPersonalStep(
          key: const ValueKey('driver-personal'),
          state: state,
        ),
        ProfileFormStep.vehicle => DriverVehicleStep(
          key: const ValueKey('driver-vehicle'),
          state: state,
        ),
      },
      null => const SizedBox.shrink(key: ValueKey('blank')),
    };
  }
}
