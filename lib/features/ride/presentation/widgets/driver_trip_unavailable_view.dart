import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/core/widgets/empty_view.dart';

/// Shown when the ride is gone or is no longer one the driver can work on.
/// Back leaves the trip.
class DriverTripUnavailableView extends StatelessWidget {
  const DriverTripUnavailableView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyView(
      icon: Icons.search_off,
      title: l10n.rideNotFoundTitle,
      message: l10n.rideNotFoundMessage,
      action: AppButton(
        label: l10n.rideBackToHome,
        onPressed: () => context.pop(),
      ),
    );
  }
}
