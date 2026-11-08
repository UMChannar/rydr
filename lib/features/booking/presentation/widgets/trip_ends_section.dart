import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/pickup_address_status.dart';
import 'package:rydr/features/booking/domain/entities/pickup_source.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_state.dart';
import 'package:rydr/features/booking/presentation/widgets/route_dots_connector.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_summary_row.dart';

/// The two ends of the trip with the route dots between them. Tapping a row
/// opens the search to change that end.
class TripEndsSection extends StatelessWidget {
  const TripEndsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return BlocBuilder<BookingBloc, BookingState>(
      buildWhen: (previous, current) =>
          previous.pickup != current.pickup ||
          previous.pickupSource != current.pickupSource ||
          previous.pickupAddressStatus != current.pickupAddressStatus ||
          previous.dropoff != current.dropoff,
      builder: (context, state) {
        final pickup = state.pickup;
        final dropoff = state.dropoff;
        final isCurrent = state.pickupSource == PickupSource.currentLocation;
        return IntrinsicHeight(
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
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
                        Routes.riderSearch(PlaceTarget.pickup.pathSegment),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(color: colors.outline),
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
                        Routes.riderSearch(PlaceTarget.dropoff.pathSegment),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
