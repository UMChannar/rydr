import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/driver/data/datasources/simulated_session_seeder.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';

import '../../../../helpers/fake_clock.dart';

void main() {
  List<OnlineSessionModel> seed(DateTime nowLocal) =>
      SimulatedSessionSeeder(clock: FakeClock(nowLocal.toUtc()))('driver');

  test('gives a session for each shift of the last 7 days', () {
    final sessions = seed(DateTime(2026, 11, 28, 23));

    expect(sessions, hasLength(14));
    expect(
      sessions.first.toEntity().start.toLocal(),
      DateTime(2026, 11, 22, 9),
    );
    expect(
      sessions.first.toEntity().end!.toLocal(),
      DateTime(2026, 11, 22, 13),
    );
    expect(
      sessions.last.toEntity().start.toLocal(),
      DateTime(2026, 11, 28, 17),
    );
    expect(sessions.last.toEntity().end!.toLocal(), DateTime(2026, 11, 28, 21));
    expect(sessions.every((s) => !s.isOpen), isTrue);
  });

  test('cuts a running shift short at now', () {
    final now = DateTime(2026, 11, 28, 10, 30);
    final sessions = seed(now);

    expect(sessions, hasLength(13));
    expect(sessions.last.toEntity().start.toLocal(), DateTime(2026, 11, 28, 9));
    expect(sessions.last.toEntity().end!.toLocal(), now);
  });

  test('leaves out shifts that start after now', () {
    final sessions = seed(DateTime(2026, 11, 28, 8, 59));

    expect(sessions, hasLength(12));
    expect(
      sessions.last.toEntity().start.toLocal(),
      DateTime(2026, 11, 27, 17),
    );
  });

  test('nothing ends after now', () {
    final now = DateTime(2026, 11, 28, 0, 30);
    final nowMs = now.toUtc().millisecondsSinceEpoch;

    expect(seed(now).every((s) => s.endedAtMs! <= nowMs), isTrue);
  });
}
