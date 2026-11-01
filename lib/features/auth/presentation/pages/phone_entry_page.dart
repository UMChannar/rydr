import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/di/injection.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_bloc.dart';
import 'package:rydr/features/auth/presentation/bloc/phone_entry_state.dart';
import 'package:rydr/features/auth/presentation/widgets/phone_entry_view.dart';

class PhoneEntryPage extends StatelessWidget {
  const PhoneEntryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PhoneEntryBloc>(),
      child: BlocListener<PhoneEntryBloc, PhoneEntryState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == PhoneEntryStatus.success,
        listener: (context, state) => context.push(Routes.otpVerify),
        child: const PhoneEntryView(),
      ),
    );
  }
}
