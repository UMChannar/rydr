import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/core/utils/local_days.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';

/// Makes up the driver's last week of online time for the demo: one session
/// per shift, so the Online tile has something to show. A session that would
/// run past now is cut short at now.
class SimulatedSessionSeeder {
  const SimulatedSessionSeeder({required this._clock});

  /// The driver's working hours, in local time. Keep in step with
  /// `SimulatedHistorySeeder.shifts` in the ride feature, whose trips fall
  /// inside these shifts.
  static const shifts = <({int startHour, int endHour})>[
    (startHour: 9, endHour: 13),
    (startHour: 17, endHour: 21),
  ];

  /// The days of sessions, today included.
  static const days = 7;

  final Clock _clock;

  List<OnlineSessionModel> call(String driverId) {
    final now = _clock.now();
    final nowMs = now.millisecondsSinceEpoch;
    return [
      for (final day in LocalDays.lastDays(days, nowLocal: now.toLocal()))
        for (final shift in shifts)
          ?_session(
            start: DateTime(
              day.year,
              day.month,
              day.day,
              shift.startHour,
            ).toUtc().millisecondsSinceEpoch,
            end: DateTime(
              day.year,
              day.month,
              day.day,
              shift.endHour,
            ).toUtc().millisecondsSinceEpoch,
            nowMs: nowMs,
          ),
    ];
  }

  OnlineSessionModel? _session({
    required int start,
    required int end,
    required int nowMs,
  }) {
    if (start >= nowMs) return null;
    return OnlineSessionModel(
      startedAtMs: start,
      endedAtMs: end > nowMs ? nowMs : end,
    );
  }
}
