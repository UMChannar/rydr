import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/core/widgets/empty_view.dart';
import 'package:rydr/core/widgets/error_view.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_event.dart';
import 'package:rydr/features/booking/presentation/bloc/place_search_state.dart';
import 'package:rydr/features/booking/presentation/widgets/place_list_skeleton.dart';
import 'package:rydr/features/booking/presentation/widgets/place_list_tile.dart';
import 'package:rydr/features/booking/presentation/widgets/place_section_header.dart';

/// Search results for the current query: skeleton while loading, the list,
/// an empty message, or the error with a retry. Fills the space it is given.
class PlaceResultsSection extends StatelessWidget {
  const PlaceResultsSection({
    super.key,
    required this.origin,
    required this.onSelected,
  });

  final Coordinates origin;
  final ValueChanged<Place> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<PlaceSearchBloc, PlaceSearchState>(
      builder: (context, state) => switch (state.status) {
        PlaceSearchStatus.initial => const SizedBox.shrink(),
        PlaceSearchStatus.loading => const PlaceListSkeleton(),
        PlaceSearchStatus.empty => EmptyView(
          icon: Icons.search_off,
          title: l10n.placeSearchEmptyTitle,
          message: l10n.placeSearchEmptyBody,
        ),
        PlaceSearchStatus.failure => ErrorView(
          message: state.failure?.message ?? '',
          onRetry: () =>
              context.read<PlaceSearchBloc>().add(const PlaceSearchRetried()),
        ),
        PlaceSearchStatus.success => ListView(
          padding: EdgeInsets.zero,
          children: [
            PlaceSectionHeader(l10n.placeSearchResultsHeader),
            for (final (index, place) in state.results.indexed)
              PlaceListTile(
                place: place,
                origin: origin,
                query: state.query,
                emphasized: index == 0,
                onTap: () => onSelected(place),
              ),
          ],
        ),
      },
    );
  }
}
