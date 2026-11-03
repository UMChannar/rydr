import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/presentation/widgets/saved_place_card.dart';

/// The Home or Work slot as a card. Set: tap picks the place, hold changes
/// it. Unset: tap opens the search to set it.
class SavedPlaceSlot extends StatelessWidget {
  const SavedPlaceSlot({
    super.key,
    required this.target,
    required this.saved,
    required this.loading,
    required this.onPlaceChosen,
  });

  /// [PlaceTarget.home] or [PlaceTarget.work].
  final PlaceTarget target;
  final SavedPlace? saved;
  final bool loading;
  final ValueChanged<Place> onPlaceChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isHome = target == PlaceTarget.home;
    final current = saved;
    void change() => context.push(Routes.riderSearch(target.pathSegment));
    return SavedPlaceCard(
      icon: isHome ? Icons.home_outlined : Icons.work_outline,
      title: isHome ? l10n.savedPlaceHome : l10n.savedPlaceWork,
      subtitle: loading
          ? ''
          : current == null
          ? l10n.savedPlaceNotSet
          : current.place.name,
      highlighted: isHome,
      onTap: loading
          ? null
          : current == null
          ? change
          : () => onPlaceChosen(current.place),
      onLongPress: current == null || loading ? null : change,
      longPressHint: current == null ? null : l10n.savedPlaceChangeHint,
    );
  }
}
