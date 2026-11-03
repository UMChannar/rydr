import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rydr/core/router/routes.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/domain/entities/saved_place.dart';
import 'package:rydr/features/booking/presentation/widgets/place_shortcut_chip.dart';

/// The Home or Work chip. Set: tap picks the place, hold changes it. Unset:
/// tap opens the search to set it.
class SavedPlaceChip extends StatelessWidget {
  const SavedPlaceChip({
    super.key,
    required this.saved,
    required this.target,
    required this.icon,
    required this.label,
    required this.onPlaceChosen,
    this.iconColor,
  });

  final SavedPlace? saved;
  final PlaceTarget target;
  final IconData icon;
  final String label;
  final Color? iconColor;
  final ValueChanged<Place> onPlaceChosen;

  @override
  Widget build(BuildContext context) {
    final current = saved;
    void change() => context.push(Routes.riderSearch(target.pathSegment));
    return PlaceShortcutChip(
      icon: icon,
      label: label,
      iconColor: iconColor,
      onTap: current == null ? change : () => onPlaceChosen(current.place),
      onLongPress: current == null ? null : change,
      longPressHint: current == null ? null : context.l10n.savedPlaceChangeHint,
    );
  }
}
