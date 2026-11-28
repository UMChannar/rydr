/// Local calendar days. Boundaries come from the local `DateTime(y, m, d)`
/// constructor, never from adding 24 hours, so daylight saving cannot skew them.
abstract final class LocalDays {
  /// Midnight at the start of [local]'s day.
  static DateTime startOf(DateTime local) =>
      DateTime(local.year, local.month, local.day);

  /// The starts of the last [count] local days, oldest first, today last.
  static List<DateTime> lastDays(int count, {required DateTime nowLocal}) => [
    for (var i = count - 1; i >= 0; i--)
      DateTime(nowLocal.year, nowLocal.month, nowLocal.day - i),
  ];

  /// From the start of the oldest of the last [count] days to the start of the
  /// day after today ([end] is exclusive).
  static ({DateTime start, DateTime end}) window(
    int count, {
    required DateTime nowLocal,
  }) => (
    start: lastDays(count, nowLocal: nowLocal).first,
    end: DateTime(nowLocal.year, nowLocal.month, nowLocal.day + 1),
  );
}
