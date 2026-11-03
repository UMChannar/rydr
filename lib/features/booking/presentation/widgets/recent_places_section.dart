import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/widgets/place_list_skeleton.dart';
import 'package:rydr/features/booking/presentation/widgets/place_list_tile.dart';
import 'package:rydr/features/booking/presentation/widgets/place_section_header.dart';

/// The recent destinations: loading rows, the list (newest first, at most
/// [limit]), nothing when there are none, or a retry when they failed.
class RecentPlacesSection extends StatelessWidget {
  const RecentPlacesSection({
    super.key,
    required this.origin,
    required this.onSelected,
    this.limit,
  });

  final Coordinates origin;
  final ValueChanged<Place> onSelected;
  final int? limit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PlaceShortcutsBloc, PlaceShortcutsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.recents != current.recents,
      builder: (context, state) {
        switch (state.status) {
          case PlaceShortcutsStatus.initial || PlaceShortcutsStatus.loading:
            return PlaceListSkeleton(rows: limit ?? 3);
          case PlaceShortcutsStatus.failure:
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  state.failure?.message ?? '',
                  style: context.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: () => context.read<PlaceShortcutsBloc>().add(
                    const PlaceShortcutsSubscriptionRequested(),
                  ),
                  child: Text(l10n.errorViewRetry),
                ),
              ],
            );
          case PlaceShortcutsStatus.success:
            final recents = limit == null
                ? state.recents
                : state.recents.take(limit!).toList();
            if (recents.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlaceSectionHeader(l10n.placeSearchRecentHeader),
                for (final place in recents)
                  PlaceListTile(
                    place: place,
                    origin: origin,
                    icon: Icons.history,
                    onTap: () => onSelected(place),
                  ),
              ],
            );
        }
      },
    );
  }
}
