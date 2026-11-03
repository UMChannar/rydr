import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/booking/domain/services/match_highlighter.dart';

void main() {
  final cases = <(String, String, (int, int)?)>[
    ('Centaurus Mall', 'Centa', (0, 5)),
    ('Centaurus Mall', 'centa', (0, 5)),
    ('Centaurus Mall', 'MALL', (10, 14)),
    ('Centaurus Mall', '  mall ', (10, 14)),
    ('Centaurus Mall', 'xyz', null),
    ('Centaurus Mall', '', null),
    ('Centaurus Mall', '   ', null),
    ('aa aa', 'aa', (0, 2)),
  ];
  for (final (text, query, expected) in cases) {
    test('"$query" in "$text" is $expected', () {
      expect(MatchHighlighter.firstMatch(text, query), expected);
    });
  }
}
