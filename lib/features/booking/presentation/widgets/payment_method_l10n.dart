import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/l10n/app_localizations.dart';

extension PaymentMethodL10n on PaymentMethod {
  /// "Cash" or "Visa •••• 4242".
  String label(AppLocalizations l10n) => switch (this) {
    CashPayment() => l10n.paymentMethodCash,
    CardPayment(:final brand, :final last4) => l10n.paymentMethodSavedCard(
      brand,
      last4,
    ),
  };
}
