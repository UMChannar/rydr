import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';
import 'package:rydr/features/driver/domain/repositories/driver_availability_repository.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions.dart';
import 'package:rydr/features/driver/domain/usecases/watch_online_sessions_params.dart';

import '../../driver_fixtures.dart';

class _MockRepository extends Mock implements DriverAvailabilityRepository {}

void main() {
  test('forwards the params and the repository results', () async {
    final repository = _MockRepository();
    final since = DateTime.utc(2026, 11, 8);
    final session = OnlineSession(start: DateTime.utc(2026, 11, 9, 9));
    when(
      () => repository.watchOnlineSessions(sampleDriverId, since: since),
    ).thenAnswer(
      (_) => Stream.fromIterable([
        Ok<List<OnlineSession>>([session]),
        const Err<List<OnlineSession>>(ServerFailure()),
      ]),
    );

    final results = await WatchOnlineSessions(repository)(
      WatchOnlineSessionsParams(driverId: sampleDriverId, since: since),
    ).toList();

    expect((results[0] as Ok<List<OnlineSession>>).value, [session]);
    expect(results[1], isA<Err<List<OnlineSession>>>());
    verify(
      () => repository.watchOnlineSessions(sampleDriverId, since: since),
    ).called(1);
  });

  test('params hide the driver id', () {
    expect(
      WatchOnlineSessionsParams(
        driverId: sampleDriverId,
        since: DateTime.utc(2026),
      ).toString(),
      isNot(contains(sampleDriverId)),
    );
  });
}
