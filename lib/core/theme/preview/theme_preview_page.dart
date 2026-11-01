import 'package:flutter/material.dart';
import 'package:rydr/core/theme/app_button_themes.dart';
import 'package:rydr/core/theme/app_sizes.dart';
import 'package:rydr/core/theme/app_spacing.dart';
import 'package:rydr/core/theme/preview/token_swatch.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

class ThemePreviewPage extends StatelessWidget {
  const ThemePreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final colors = context.appColors;
    final text = context.textTheme;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.themePreviewTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                TokenSwatch(color: cs.primary),
                TokenSwatch(color: colors.success),
                TokenSwatch(color: colors.danger),
                TokenSwatch(color: colors.location),
                TokenSwatch(color: colors.accent),
                TokenSwatch(color: colors.strong),
                TokenSwatch(color: colors.outline),
                TokenSwatch(color: colors.muted),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(l10n.themePreviewFare, style: text.displaySmall),
            Text(l10n.themePreviewHeadline, style: text.headlineMedium),
            Text(l10n.themePreviewTitleSample, style: text.titleLarge),
            Text(l10n.themePreviewBody, style: text.bodyMedium),
            Text(
              l10n.themePreviewLabel,
              style: text.labelMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: () {},
              child: Text(l10n.themePreviewPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              style: AppButtonThemes.strong(colors),
              onPressed: () {},
              child: Text(l10n.themePreviewStrong),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () {},
              child: Text(l10n.themePreviewOutline),
            ),
            TextButton(onPressed: () {}, child: Text(l10n.themePreviewLink)),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.themePreviewInputLabel,
              style: text.labelMedium?.copyWith(color: colors.muted),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              decoration: InputDecoration(hintText: l10n.themePreviewInputHint),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              decoration: InputDecoration(
                hintText: l10n.themePreviewInputHint,
                errorText: l10n.themePreviewInputError,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilterChip(
                  label: Text(l10n.themePreviewChip),
                  selected: true,
                  onSelected: (_) {},
                ),
                FilterChip(
                  label: Text(l10n.themePreviewChip),
                  selected: false,
                  onSelected: (_) {},
                ),
              ],
            ),
            SwitchListTile(
              value: true,
              onChanged: (_) {},
              title: Text(l10n.themePreviewSwitch),
            ),
            const SizedBox(height: AppSpacing.md),
            const LinearProgressIndicator(value: 0.38),
            const SizedBox(height: AppSpacing.xl),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_taxi_outlined),
                title: Text(l10n.themePreviewTitleSample),
                subtitle: Text(l10n.themePreviewBody),
                trailing: Text(l10n.themePreviewFare),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            OutlinedButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.themePreviewSnackbarMessage)),
              ),
              child: Text(l10n.themePreviewShowSnackbar),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (_) => SizedBox(
                  height: AppSizes.previewSheetHeight,
                  child: Center(child: Text(l10n.themePreviewTitleSample)),
                ),
              ),
              child: Text(l10n.themePreviewShowSheet),
            ),
          ],
        ),
      ),
    );
  }
}
