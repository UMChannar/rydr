import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/presentation/widgets/trip_duration_l10n.dart';
import 'package:rydr/l10n/app_localizations.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  for (final (seconds, text) in [
    (0, '1 min'),
    (20, '1 min'),
    (90, '2 min'),
    (1080, '18 min'),
    (3569, '59 min'),
    (3570, '1 h 0 min'),
    (3900, '1 h 5 min'),
    (7500, '2 h 5 min'),
  ]) {
    test('$seconds s is "$text"', () {
      expect(l10n.tripDuration(seconds), text);
    });
  }
}
