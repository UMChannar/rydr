import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/duration_format.dart';

void main() {
  const cases = [
    (Duration.zero, '0:00'),
    (Duration(seconds: 5), '0:05'),
    (Duration(seconds: 59, milliseconds: 900), '0:59'),
    (Duration(minutes: 3), '3:00'),
    (Duration(minutes: 2, seconds: 7), '2:07'),
    (Duration(minutes: 75, seconds: 1), '75:01'),
    (Duration(seconds: -4), '0:00'),
  ];
  for (final (duration, text) in cases) {
    test('$duration reads $text', () => expect(formatClock(duration), text));
  }
}
