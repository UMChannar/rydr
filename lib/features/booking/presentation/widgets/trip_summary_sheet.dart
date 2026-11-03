import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/widgets/route_dots_connector.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_row.dart';

/// Replaces the "Where to?" sheet once a drop-off is chosen: the two ends of
/// the trip (tap to change either) and a note on what comes next.
class TripSummarySheet extends StatelessWidget {
  const TripSummarySheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: BlocBuilder<BookingBloc, BookingState>(
            buildWhen: (previous, current) =>
                previous.pickup != current.pickup ||
                previous.pickupSource != current.pickupSource ||
                previous.pickupAddressStatus != current.pickupAddressStatus ||
                previous.dropoff != current.dropoff,
            builder: (context, state) {
              final pickup = state.pickup;
              final dropoff = state.dropoff;
              final isCurrent =
                  state.pickupSource == PickupSource.currentLocation;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.handle,
                        borderRadius: BorderRadius.circular(
                          AppSizes.dragHandle.height,
                        ),
                      ),
                      child: SizedBox.fromSize(size: AppSizes.dragHandle),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.tripSummaryTitle,
                          style: context.textTheme.headlineSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.tripSummaryClear,
                        onPressed: () => context.read<BookingBloc>().add(
                          const BookingCleared(),
                        ),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  IntrinsicHeight(
                    child: Row(
                      children: [
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.lg,
                          ),
                          child: RouteDotsConnector(),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            children: [
                              TripSummaryRow(
                                title: pickup == null
                                    ? l10n.tripSummaryChoosePickup
                                    : isCurrent
                                    ? l10n.placeSearchCurrentLocation
                                    : pickup.name,
                                subtitle: pickup == null
                                    ? null
                                    : isCurrent
                                    ? (pickup.name.isNotEmpty
                                          ? pickup.name
                                          : switch (state.pickupAddressStatus) {
                                              PickupAddressStatus.resolving =>
                                                l10n.tripSummaryFindingAddress,
                                              PickupAddressStatus.failed =>
                                                l10n.tripSummaryAddressUnavailable,
                                              _ => null,
                                            })
                                    : pickup.address,
                                titleColor: isCurrent && pickup != null
                                    ? colors.onLocationContainer
                                    : pickup == null
                                    ? colors.muted
                                    : null,
                                hint: l10n.tripSummaryEditPickup,
                                onTap: () => context.push(
                                  Routes.riderSearch(
                                    PlaceTarget.pickup.pathSegment,
                                  ),
                                ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: colors.outline,
                                ),
                                child: const SizedBox(
                                  height: AppSizes.borderThin,
                                  width: double.infinity,
                                ),
                              ),
                              TripSummaryRow(
                                title: dropoff?.name ?? '',
                                subtitle: dropoff?.address,
                                hint: l10n.tripSummaryEditDropoff,
                                onTap: () => context.push(
                                  Routes.riderSearch(
                                    PlaceTarget.dropoff.pathSegment,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: AppSizes.reasonIcon,
                        color: colors.muted,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.tripSummaryComingNext,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
