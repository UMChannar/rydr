import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/earnings/presentation/widgets/online_duration_l10n.dart';
import 'package:rydr/l10n/app_localizations_en.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final cases = <(Duration, String)>[
    (Duration.zero, '0m'),
    (const Duration(seconds: 59), '0m'),
    (const Duration(minutes: 35), '35m'),
    (const Duration(minutes: 59, seconds: 59), '59m'),
    (const Duration(hours: 1), '1h 0m'),
    (const Duration(hours: 4, minutes: 12, seconds: 40), '4h 12m'),
    (const Duration(hours: 26, minutes: 5), '26h 5m'),
  ];
  for (final (duration, text) in cases) {
    test('$duration reads $text', () {
      expect(l10n.onlineDuration(duration), text);
    });
  }
}
