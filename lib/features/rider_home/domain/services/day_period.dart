/// Part of the day, used to pick the greeting.
enum DayPeriod {
  morning,
  afternoon,
  evening;

  /// [local] must already be in the user's time zone.
  static DayPeriod of(DateTime local) {
    final hour = local.hour;
    if (hour >= 5 && hour <= 11) return morning;
    if (hour >= 12 && hour <= 16) return afternoon;
    return evening;
  }
}
