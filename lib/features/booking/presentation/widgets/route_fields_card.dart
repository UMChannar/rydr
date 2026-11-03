import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/booking/domain/entities/place_target.dart';
import 'package:rydr/features/booking/presentation/widgets/place_target_l10n.dart';
import 'package:rydr/features/booking/presentation/widgets/route_dots_connector.dart';
import 'package:rydr/features/booking/presentation/widgets/route_field_row.dart';

/// The pickup and drop-off fields with the dotted route between them. When
/// the screen is choosing Home or Work, only the single field is shown.
class RouteFieldsCard extends StatelessWidget {
  const RouteFieldsCard({
    super.key,
    required this.target,
    required this.pickupController,
    required this.pickupFocus,
    required this.dropoffController,
    required this.dropoffFocus,
    required this.pickupIsCurrentLocation,
    required this.onChanged,
    required this.onClear,
  });

  /// What the screen was opened for.
  final PlaceTarget target;
  final TextEditingController pickupController;
  final FocusNode pickupFocus;
  final TextEditingController dropoffController;
  final FocusNode dropoffFocus;
  final bool pickupIsCurrentLocation;
  final void Function(PlaceTarget field, String text) onChanged;
  final ValueChanged<PlaceTarget> onClear;

  bool get _showsRoute =>
      target == PlaceTarget.pickup || target == PlaceTarget.dropoff;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final dropoffField = _showsRoute ? PlaceTarget.dropoff : target;
    final dropoffRow = RouteFieldRow(
      controller: dropoffController,
      focusNode: dropoffFocus,
      hint: dropoffField.searchHint(l10n),
      semanticsLabel: _showsRoute
          ? l10n.placeSearchDropoffLabel
          : dropoffField.pickLabel(l10n),
      onChanged: (text) => onChanged(dropoffField, text),
      onClear: () => onClear(dropoffField),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md + AppSpacing.xs / 2,
          vertical: AppSpacing.xs,
        ),
        child: _showsRoute
            ? IntrinsicHeight(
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
                          RouteFieldRow(
                            controller: pickupController,
                            focusNode: pickupFocus,
                            hint: PlaceTarget.pickup.searchHint(l10n),
                            semanticsLabel: l10n.placeSearchPickupLabel,
                            isCurrentLocation: pickupIsCurrentLocation,
                            onChanged: (text) =>
                                onChanged(PlaceTarget.pickup, text),
                            onClear: () => onClear(PlaceTarget.pickup),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: context.appColors.outline,
                            ),
                            child: const SizedBox(
                              height: AppSizes.borderThin,
                              width: double.infinity,
                            ),
                          ),
                          dropoffRow,
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : dropoffRow,
      ),
    );
  }
}
