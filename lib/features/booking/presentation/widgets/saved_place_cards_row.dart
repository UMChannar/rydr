import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_bloc.dart';
import 'package:rydr/features/booking/presentation/bloc/place_shortcuts_state.dart';
import 'package:rydr/features/booking/presentation/widgets/saved_place_slot.dart';

/// The Home and Work cards on the home sheet.
class SavedPlaceCardsRow extends StatelessWidget {
  const SavedPlaceCardsRow({super.key, required this.onPlaceChosen});

  final ValueChanged<Place> onPlaceChosen;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PlaceShortcutsBloc, PlaceShortcutsState>(
      buildWhen: (previous, current) =>
          previous.status != current.status ||
          previous.home != current.home ||
          previous.work != current.work,
      builder: (context, state) {
        final loading =
            state.status == PlaceShortcutsStatus.initial ||
            state.status == PlaceShortcutsStatus.loading;
        return Row(
          children: [
            Expanded(
              child: SavedPlaceSlot(
                target: PlaceTarget.home,
                saved: state.home,
                loading: loading,
                onPlaceChosen: onPlaceChosen,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SavedPlaceSlot(
                target: PlaceTarget.work,
                saved: state.work,
                loading: loading,
                onPlaceChosen: onPlaceChosen,
              ),
            ),
          ],
        );
      },
    );
  }
}
