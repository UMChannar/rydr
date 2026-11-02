import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_state.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_personal_step.dart';
import 'package:rydr/features/profile/presentation/widgets/driver_vehicle_step.dart';
import 'package:rydr/features/profile/presentation/widgets/rider_profile_form.dart';

/// Rider: one form. Driver: two steps in one page, sharing one bloc.
class ProfileSetupView extends StatelessWidget {
  const ProfileSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    final phoneNumber = context.select<AuthBloc, String>(
      (bloc) => bloc.state.user?.phoneNumber ?? '',
    );
    return BlocListener<ProfileFormBloc, ProfileFormState>(
      listenWhen: (previous, current) =>
          (previous.failure != current.failure && current.failure != null) ||
          (previous.photoFailure != current.photoFailure &&
              current.photoFailure != null),
      listener: (context, state) {
        final message = state.failure != null
            ? state.failure!.message
            : context.l10n.profilePhotoError;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
      },
      child: BlocBuilder<ProfileFormBloc, ProfileFormState>(
        builder: (context, state) => PopScope(
          canPop: state.step == ProfileFormStep.personal,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) {
              context.read<ProfileFormBloc>().add(
                const ProfileStepBackRequested(),
              );
            }
          },
          child: Scaffold(
            body: SafeArea(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: _body(state, phoneNumber),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(ProfileFormState state, String phoneNumber) {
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
