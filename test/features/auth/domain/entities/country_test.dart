import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/auth/domain/entities/countries.dart';
import 'package:rydr/features/auth/domain/entities/country.dart';

void main() {
  group('maxInputLength', () {
    final cases = <(Country, String, int)>[
      (Countries.pakistan, '', 10),
      (Countries.pakistan, '300', 10),
      (Countries.pakistan, '0300', 11),
      (Countries.uae, '50', 9),
      (Countries.uae, '050', 10),
      (Countries.unitedKingdom, '7700', 10),
    ];

    for (final (country, digits, expected) in cases) {
      test('${country.isoCode} "$digits" allows $expected', () {
        expect(country.maxInputLength(digits), expected);
      });
    }
  });
}
