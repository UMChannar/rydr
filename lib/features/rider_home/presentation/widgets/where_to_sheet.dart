import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/booking_event.dart';
import 'package:rydr/features/booking/presentation/widgets/recent_places_section.dart';
import 'package:rydr/features/booking/presentation/widgets/saved_place_cards_row.dart';
import 'package:rydr/features/profile/presentation/bloc/user_profile_bloc.dart';
import 'package:rydr/features/rider_home/domain/services/greeting_period.dart';
import 'package:rydr/features/rider_home/presentation/widgets/where_to_search_field.dart';

/// The bottom sheet with the greeting, the destination search row, the Home
/// and Work cards and the latest recent destinations.
class WhereToSheet extends StatelessWidget {
  const WhereToSheet({super.key, required this.period});

  final GreetingPeriod period;

  /// The sheet scrolls instead of squeezing the map out on small screens.
  static const double _maxHeightShare = 0.6;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final name = context.select<UserProfileBloc, String?>(
      (bloc) => bloc.state.profile?.name,
    );
    final words = (name ?? '').trim().split(RegExp(r'\s+'));
    final firstName = words.first;
    final booking = context.read<BookingBloc>();
    void chooseDropoff(Place place) =>
        booking.add(BookingPlaceChosen(PlaceTarget.dropoff, place));
    final greeting = firstName.isEmpty
        ? l10n.riderHomeGreetingNoName(period.name)
        : l10n.riderHomeGreeting(period.name, firstName);
    return Material(
      color: colors.surface,
      elevation: AppSizes.sheetElevation,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * _maxHeightShare,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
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
                const SizedBox(height: AppSpacing.lg),
                Text(
                  greeting,
                  style: context.textTheme.titleSmall?.copyWith(
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.riderHomeWhereTo,
                  style: context.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                WhereToSearchField(
                  onTap: () => context.push(
                    Routes.riderSearch(PlaceTarget.dropoff.pathSegment),
                  ),
                  onMapTap: () async {
                    final place = await context.push<Place>(
                      Routes.riderPickOnMap(PlaceTarget.dropoff.pathSegment),
                    );
                    if (place != null) chooseDropoff(place);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                SavedPlaceCardsRow(onPlaceChosen: chooseDropoff),
                const SizedBox(height: AppSpacing.md),
                RecentPlacesSection(
                  origin: context.select<BookingBloc, Coordinates>(
                    (bloc) => bloc.state.searchOrigin,
                  ),
                  limit: 2,
                  onSelected: chooseDropoff,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
