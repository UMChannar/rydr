import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_event.dart';
import 'package:rydr/features/auth/presentation/bloc/otp_verify_state.dart';
import 'package:rydr/features/auth/presentation/widgets/otp_verify_view.dart';

class OtpVerifyPage extends StatelessWidget {
  const OtpVerifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<OtpVerifyBloc>()..add(const OtpVerifyStarted()),
      child: BlocListener<OtpVerifyBloc, OtpVerifyState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == OtpVerifyStatus.missingChallenge,
        listener: (context, state) => context.go(Routes.phoneEntry),
        child: const OtpVerifyView(),
      ),
    );
  }
}
