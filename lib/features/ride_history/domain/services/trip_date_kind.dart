import 'package:rydr/core/utils/local_days.dart';

/// How far back a trip's day is from today, for section headers.
enum TripDateKind { today, yesterday, thisWeek, older }

/// The kind of [local]'s calendar day relative to [nowLocal]. "This week" is
/// the last 7 local days, so it covers the two days before yesterday through
/// the day six days ago. A day after today counts as today.
TripDateKind kindOf(DateTime local, {required DateTime nowLocal}) {
  final day = LocalDays.startOf(local);
  final today = LocalDays.startOf(nowLocal);
  if (!day.isBefore(today)) return TripDateKind.today;
  if (!day.isBefore(DateTime(today.year, today.month, today.day - 1))) {
    return TripDateKind.yesterday;
  }
  if (!day.isBefore(DateTime(today.year, today.month, today.day - 6))) {
    return TripDateKind.thisWeek;
  }
  return TripDateKind.older;
}
