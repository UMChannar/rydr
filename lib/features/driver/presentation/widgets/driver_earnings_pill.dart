import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/features/earnings/presentation/bloc/earnings_bloc.dart';

/// Today's earnings. Shows a dash until they are loaded.
class DriverEarningsPill extends StatelessWidget {
  const DriverEarningsPill({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final text = context.textTheme;
    final earnings = context.select<EarningsBloc, int?>(
      (bloc) => bloc.state.hasData ? bloc.state.today.earnings : null,
    );
    final value = earnings == null
        ? l10n.driverStatUnavailable
        : l10n.money(earnings);
    return Semantics(
      label:
          '${l10n.driverTodayLabel}, '
          '${earnings == null ? l10n.driverStatUnavailableSemantics : value}',
      excludeSemantics: true,
      button: true,
      onTap: () => context.push(Routes.driverEarnings),
      child: Material(
        color: colors.surface,
        shape: const StadiumBorder(),
        elevation: AppSizes.mapControlElevation,
        child: Tooltip(
          message: l10n.driverEarningsPillTooltip,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => context.push(Routes.driverEarnings),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.mapControl),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.xs,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.driverTodayLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(color: colors.muted),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      style: text.titleMedium?.copyWith(color: colors.accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
