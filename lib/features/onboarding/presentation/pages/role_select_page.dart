import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/role_select_state.dart';
import 'package:rydr/features/onboarding/presentation/widgets/role_select_view.dart';

/// Does not navigate on success: once the role is saved the role guard moves
/// the user to the matching home.
class RoleSelectPage extends StatelessWidget {
  const RoleSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RoleSelectCubit>(),
      child: BlocListener<RoleSelectCubit, RoleSelectState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == RoleSelectStatus.failure,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.failure!.message))),
        child: const RoleSelectView(),
      ),
    );
  }
}
