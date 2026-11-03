import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/widgets/place_shortcut_chip.dart';
import 'package:rydr/features/booking/presentation/widgets/saved_place_chip.dart';

/// Home, Work and "Choose on map". A set chip picks its place; an unset one
/// opens the search to set it. Holding a set chip changes it.
class PlaceShortcutChips extends StatelessWidget {
  const PlaceShortcutChips({
    super.key,
    required this.showSavedPlaces,
    required this.onPlaceChosen,
    required this.onChooseOnMap,
  });

  /// Home and Work are hidden while one of them is being chosen.
  final bool showSavedPlaces;
  final ValueChanged<Place> onPlaceChosen;
  final VoidCallback onChooseOnMap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    return BlocBuilder<PlaceShortcutsBloc, PlaceShortcutsState>(
      buildWhen: (previous, current) =>
          previous.home != current.home || previous.work != current.work,
      builder: (context, state) {
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (showSavedPlaces) ...[
              SavedPlaceChip(
                saved: state.home,
                target: PlaceTarget.home,
                icon: Icons.home_outlined,
                label: l10n.savedPlaceHome,
                iconColor: colors.accent,
                onPlaceChosen: onPlaceChosen,
              ),
              SavedPlaceChip(
                saved: state.work,
                target: PlaceTarget.work,
                icon: Icons.work_outline,
                label: l10n.savedPlaceWork,
                onPlaceChosen: onPlaceChosen,
              ),
            ],
            PlaceShortcutChip(
              icon: Icons.place_outlined,
              label: l10n.placeSearchChooseOnMap,
              onTap: onChooseOnMap,
            ),
          ],
        );
      },
    );
  }
}
