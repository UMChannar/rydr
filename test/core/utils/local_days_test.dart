import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/utils/local_days.dart';

void main() {
  group('startOf', () {
    test('drops the time of day', () {
      expect(
        LocalDays.startOf(DateTime(2026, 11, 28, 23, 59, 59, 999)),
        DateTime(2026, 11, 28),
      );
    });
  });

  group('lastDays', () {
    test('lists days oldest first with today last', () {
      expect(LocalDays.lastDays(3, nowLocal: DateTime(2026, 11, 28, 15, 30)), [
        DateTime(2026, 11, 26),
        DateTime(2026, 11, 27),
        DateTime(2026, 11, 28),
      ]);
    });

    test('crosses a month boundary', () {
      expect(LocalDays.lastDays(3, nowLocal: DateTime(2026, 3, 1, 8)), [
        DateTime(2026, 2, 27),
        DateTime(2026, 2, 28),
        DateTime(2026, 3, 1),
      ]);
    });

    test('crosses a year boundary', () {
      expect(LocalDays.lastDays(3, nowLocal: DateTime(2027, 1, 1)), [
        DateTime(2026, 12, 30),
        DateTime(2026, 12, 31),
        DateTime(2027, 1, 1),
      ]);
    });

    test('a count of 1 is today alone', () {
      expect(LocalDays.lastDays(1, nowLocal: DateTime(2026, 11, 28, 9)), [
        DateTime(2026, 11, 28),
      ]);
    });

    test('a count of 30 gives 30 distinct days ending today', () {
      final days = LocalDays.lastDays(30, nowLocal: DateTime(2026, 11, 28));
      expect(days, hasLength(30));
      expect(days.first, DateTime(2026, 10, 30));
      expect(days.last, DateTime(2026, 11, 28));
      expect(days.toSet(), hasLength(30));
    });
  });

  group('window', () {
    test('starts on the oldest day and ends on the start of tomorrow', () {
      final window = LocalDays.window(7, nowLocal: DateTime(2026, 11, 28, 23));
      expect(window.start, DateTime(2026, 11, 22));
      expect(window.end, DateTime(2026, 11, 29));
    });

    test('the end is exclusive: tomorrow midnight is outside', () {
      final window = LocalDays.window(1, nowLocal: DateTime(2026, 11, 28));
      expect(window.start, DateTime(2026, 11, 28));
      expect(window.end, DateTime(2026, 11, 29));
      expect(
        DateTime(2026, 11, 29).isBefore(window.end),
        isFalse,
        reason: 'the end instant is not inside the window',
      );
    });

    test('rolls the end over a month and a year', () {
      expect(
        LocalDays.window(2, nowLocal: DateTime(2026, 12, 31, 12)).end,
        DateTime(2027, 1, 1),
      );
      expect(
        LocalDays.window(2, nowLocal: DateTime(2026, 2, 28, 12)).end,
        DateTime(2026, 3, 1),
      );
    });
  });
}
