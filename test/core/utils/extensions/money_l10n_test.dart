import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/extensions/money_l10n.dart';
import 'package:rydr/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  for (final (paisa, text) in [
    (0, 'Rs 0'),
    (24000, 'Rs 240'),
    (52000, 'Rs 520'),
    (125000, 'Rs 1,250'),
    (12345600, 'Rs 123,456'),
    (49, 'Rs 0'),
    (50, 'Rs 1'),
    (149, 'Rs 1'),
    (150, 'Rs 2'),
  ]) {
    test('$paisa paisa is "$text"', () {
      expect(l10n.money(paisa), text);
    });
  }
}
