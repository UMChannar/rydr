import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_bloc.dart';
import 'package:rydr/features/profile/presentation/bloc/profile_form_event.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/profile/presentation/widgets/profile_setup_view.dart';

/// The router guard only opens this once the profile has loaded, so it has no
/// loading state of its own. The form bloc starts from a snapshot of the
/// profile; later profile updates do not reset what the user typed.
class ProfileSetupPage extends StatelessWidget {
  const ProfileSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final profile = context.read<UserProfileBloc>().state.profile;
    if (profile == null) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) => sl<ProfileFormBloc>()..add(ProfileFormStarted(profile)),
      child: const ProfileSetupView(),
    );
  }
}
