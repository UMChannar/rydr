import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';
import 'package:rydr/features/auth/presentation/widgets/country_flag.dart';

/// Pops with the chosen [Country].
class CountryPickerSheet extends StatelessWidget {
  const CountryPickerSheet({super.key, required this.selected});

  final Country selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              l10n.countryPickerTitle,
              style: context.textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final country in Countries.all)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    leading: CountryFlag(isoCode: country.isoCode),
                    title: Text(l10n.countryName(country.isoCode)),
                    trailing: Text(
                      country.dialCode,
                      style: context.textTheme.titleMedium,
                    ),
                    selected: country == selected,
                    onTap: () => Navigator.of(context).pop(country),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
