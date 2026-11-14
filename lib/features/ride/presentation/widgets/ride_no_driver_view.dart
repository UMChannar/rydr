import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/app_button.dart';
import 'package:rydr/features/profile/presentation/widgets/ride_type_l10n.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_bloc.dart';
import 'package:rydr/features/ride/presentation/bloc/ride_event.dart';

class RideNoDriverView extends StatelessWidget {
  const RideNoDriverView({
    super.key,
    required this.ride,
    required this.submitting,
  });
  final Ride ride;
  final bool submitting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.no_transfer,
                  size: AppSizes.feedbackIcon,
                  color: context.appColors.muted,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  l10n.rideNoDriverTitle,
                  style: context.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.rideNoDriverMessage(ride.rideType.label(l10n)),
                style: context.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.errorViewRetry,
                isLoading: submitting,
                onPressed: () =>
                    context.read<RideBloc>().add(const RideRetryRequested()),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: AppSizes.tapTarget,
                child: TextButton(
                  onPressed: () => context.go(Routes.riderHome),
                  child: Text(l10n.rideBackToHome),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
