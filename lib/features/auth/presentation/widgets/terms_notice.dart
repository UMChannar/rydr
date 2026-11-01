import 'package:flutter/material.dart';
import 'package:rydr/core/utils/extensions/context_extensions.dart';

/// Terms and privacy are emphasized but not tappable yet (no documents).
class TermsNotice extends StatelessWidget {
  const TermsNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final base = context.textTheme.bodySmall!.copyWith(
      color: context.appColors.muted,
    );
    final strong = base.copyWith(fontWeight: FontWeight.w700);
    final terms = l10n.termsLabel;
    final privacy = l10n.privacyLabel;
    final text = l10n.phoneEntryTerms(terms, privacy);

    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final label in [terms, privacy]) {
      final start = text.indexOf(label, cursor);
      if (start < 0) continue;
      spans
        ..add(TextSpan(text: text.substring(cursor, start)))
        ..add(TextSpan(text: label, style: strong));
      cursor = start + label.length;
    }
    spans.add(TextSpan(text: text.substring(cursor)));

    return Text.rich(
      TextSpan(children: spans, style: base),
      textAlign: TextAlign.center,
    );
  }
}
