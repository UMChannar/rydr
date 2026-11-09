import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/ride/data/datasources/simulated_ride_remote_data_source.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';

import '../../ride_fixtures.dart';

void main() {
  late SimulatedRideRemoteDataSource source;
  final model = RideModel.fromEntity(sampleRide);

  setUp(() => source = SimulatedRideRemoteDataSource(latency: Duration.zero));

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
