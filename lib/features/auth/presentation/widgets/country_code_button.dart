import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_radius.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/presentation/widgets/country_flag.dart';
import 'package:rydr/features/auth/presentation/widgets/country_picker_sheet.dart';

class CountryCodeButton extends StatelessWidget {
  const CountryCodeButton({
    super.key,
    required this.country,
    required this.onChanged,
    this.enabled = true,
  });

  final Country country;
  final ValueChanged<Country> onChanged;
  final bool enabled;

  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<Country>(
      context: context,
      builder: (_) => CountryPickerSheet(selected: country),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      button: true,
      enabled: enabled,
      label: context.l10n.countryCodeButtonSemantics(
        context.l10n.countryName(country.isoCode),
        country.dialCode,
      ),
      onTap: enabled ? () => _pick(context) : null,
      excludeSemantics: true,
      child: Material(
        color: context.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.control),
          side: BorderSide(
            color: colors.controlBorder,
            width: AppSizes.borderThin,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.control),
          onTap: enabled ? () => _pick(context) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.inputHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CountryFlag(isoCode: country.isoCode),
                  const SizedBox(width: AppSpacing.sm),
                  Text(country.dialCode, style: context.textTheme.titleLarge),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(Icons.expand_more, color: colors.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
