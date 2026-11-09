import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_opacity.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_event.dart';
import 'package:rydr/features/booking/presentation/bloc/checkout_state.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_icon.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/payment_method_sheet.dart';

/// "Cash ⌄" above the confirm button. Tapping it opens the payment picker;
/// it is disabled while a ride is being requested.
class PaymentMethodRow extends StatelessWidget {
  const PaymentMethodRow({super.key});

  static Future<void> _pick(BuildContext context) async {
    final checkout = context.read<CheckoutBloc>();
    if (checkout.state.methodsStatus == PaymentMethodsStatus.failure) {
      checkout.add(const CheckoutStarted());
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider.value(
        value: checkout,
        child: const PaymentMethodSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return BlocBuilder<CheckoutBloc, CheckoutState>(
      buildWhen: (previous, current) =>
          previous.selectedPayment != current.selectedPayment ||
          previous.isSubmitting != current.isSubmitting,
      builder: (context, state) {
        final method = state.selectedPayment;
        final label = method.label(l10n);
        final enabled = !state.isSubmitting;
        final onTap = enabled ? () => _pick(context) : null;
        return Semantics(
          button: true,
          enabled: enabled,
          label: l10n.paymentMethodRowSemantics(label),
          onTapHint: l10n.paymentMethodChangeHint,
          onTap: onTap,
          excludeSemantics: true,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AnimatedOpacity(
              opacity: enabled ? 1 : AppOpacity.disabled,
              duration: const Duration(milliseconds: 200),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                onTap: onTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSizes.tapTarget,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          method.icon,
                          size: AppSizes.placeIcon,
                          color: colors.ink,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.labelLarge,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Icon(Icons.expand_more, color: colors.muted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
