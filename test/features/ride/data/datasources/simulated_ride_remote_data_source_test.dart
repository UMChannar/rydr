import 'package:rydr/features/ride/domain/entities/cancel_reason.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/data/datasources/simulated_ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';

import '../../ride_fixtures.dart';

void main() {
  late SimulatedRideRemoteDataSource source;
  final model = RideModel.fromEntity(sampleRide);

  setUp(() => source = SimulatedRideRemoteDataSource(latency: Duration.zero));

  test('getRide returns null or the saved ride', () async {
    expect(await source.getRide(sampleRideId), isNull);
    await source.createRide(model);
    expect(await source.getRide(sampleRideId), model);
  });
  test('status update persists reason and emits to watchers', () async {
    await source.createRide(model);
    final emissions = <RideModel?>[];
    final subscription = source.watchRide(sampleRideId).listen(emissions.add);
    await pumpEventQueue();
    final updated = await source.updateStatus(
      sampleRideId,
      from: RideStatus.requested,
      to: RideStatus.cancelledByRider,
      cancelReason: CancelReason.other,
    );
    await pumpEventQueue();
    expect(updated.status, RideStatus.cancelledByRider);
    expect(updated.cancelReason, CancelReason.other);
    expect(await source.getRide(sampleRideId), updated);
    expect(emissions, [model, updated]);
    await subscription.cancel();
  });
  test('stale status throws and leaves the stored ride unchanged', () async {
    await source.createRide(model);
    final updated = await source.updateStatus(
      sampleRideId,
      from: RideStatus.requested,
      to: RideStatus.accepted,
    );
    await expectLater(
      source.updateStatus(
        sampleRideId,
        from: RideStatus.requested,
        to: RideStatus.noDriverFound,
      ),
      throwsA(
        isA<ServerException>().having(
          (e) => e.message,
          'message',
          'Ride status changed',
        ),
      ),
    );
    expect(await source.getRide(sampleRideId), updated);
  });
  test('updating a missing ride throws', () async {
    await expectLater(
      source.updateStatus(
        'missing',
        from: RideStatus.requested,
        to: RideStatus.accepted,
      ),
      throwsA(isA<ServerException>()),
    );
  });

  test('an unknown ride is null', () async {
    expect(await source.watchRide('missing').first, isNull);
  });

  test('a created ride can be watched', () async {
    await source.createRide(model);

    expect(await source.watchRide(sampleRideId).first, model);
  });

  test('a watcher sees the ride once it is created', () async {
    final emissions = <RideModel?>[];
    final subscription = source.watchRide(sampleRideId).listen(emissions.add);
    await pumpEventQueue();

    await source.createRide(model);
    await pumpEventQueue();

    expect(emissions, [null, model]);
    await subscription.cancel();
  });

  test('other rides do not wake a watcher', () async {
    final emissions = <RideModel?>[];
    final subscription = source.watchRide('other').listen(emissions.add);
    await pumpEventQueue();

    await source.createRide(model);
    await pumpEventQueue();

    expect(emissions, [null]);
    await subscription.cancel();
  });
}
