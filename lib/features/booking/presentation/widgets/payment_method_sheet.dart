import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_tile.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_methods_skeleton.dart';
import 'package:rydr/features/booking/presentation/widgets/ride_options_message.dart';

/// The payment picker. Tapping a method selects it at once; Done closes it.
class PaymentMethodSheet extends StatelessWidget {
  const PaymentMethodSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: BlocBuilder<CheckoutBloc, CheckoutState>(
          builder: (context, state) {
            final body = switch (state.methodsStatus) {
              PaymentMethodsStatus.success => [
                for (final (i, method) in state.paymentMethods.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  PaymentMethodTile(
                    method: method,
                    selected: method == state.selectedPayment,
                    onTap: () => context.read<CheckoutBloc>().add(
                      PaymentMethodSelected(method),
                    ),
                  ),
                ],
              ],
              PaymentMethodsStatus.failure => [
                RideOptionsMessage(
                  icon: Icons.error_outline,
                  message: state.methodsFailure?.message ?? '',
                  onRetry: () =>
                      context.read<CheckoutBloc>().add(const CheckoutStarted()),
                ),
              ],
              PaymentMethodsStatus.initial ||
              PaymentMethodsStatus.loading => [const PaymentMethodsSkeleton()],
            };
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.paymentMethodSheetTitle,
                    style: context.textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...body,
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: l10n.paymentMethodSheetDone,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
