import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_cubit.dart';
import 'package:rydr/features/onboarding/presentation/bloc/onboarding_state.dart';
import 'package:rydr/features/onboarding/presentation/widgets/onboarding_view.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OnboardingCubit>(),
      child: BlocListener<OnboardingCubit, OnboardingState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          switch (state.status) {
            case OnboardingStatus.completed:
              context.go(Routes.phoneEntry);
            case OnboardingStatus.failure:
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.failure!.message)));
            case OnboardingStatus.initial || OnboardingStatus.completing:
              break;
          }
        },
        child: const OnboardingView(),
      ),
    );
  }
}
