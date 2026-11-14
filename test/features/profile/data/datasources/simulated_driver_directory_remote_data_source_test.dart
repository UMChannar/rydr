import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/features/profile/data/datasources/simulated_driver_directory_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/driver_public_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

void main() {
  const fleetTypes = [
    RideType.bike,
    RideType.economy,
    RideType.economy,
    RideType.comfort,
    RideType.bike,
    RideType.economy,
  ];

  Future<DriverPublicProfileModel?> load(
    SimulatedDriverDirectoryRemoteDataSource source,
    String id,
  ) async {
    DriverPublicProfileModel? result;
    var done = false;
    fakeAsync((async) {
      source.getDriver(id).then((value) {
        result = value;
        done = true;
      });
      async.elapse(const Duration(seconds: 1));
    });
    expect(done, isTrue);
    return result;
  }

  test('all six fleet ids have a card of the fleet ride type', () async {
    final source = SimulatedDriverDirectoryRemoteDataSource();
    for (var i = 0; i < 6; i++) {
      final model = await load(source, 'sim-driver-${i + 1}');
      expect(model, isNotNull);
      expect(model!.rideType, fleetTypes[i]);
      expect(model.rating, inInclusiveRange(4.6, 4.9));
      expect(model.phone, isNull);
    }
  });

  test('an unknown id has no card', () async {
    final source = SimulatedDriverDirectoryRemoteDataSource();
    expect(await load(source, 'sim-driver-7'), isNull);
    expect(await load(source, 'someone'), isNull);
  });

  test('the configured phone is on every card', () async {
    final source = SimulatedDriverDirectoryRemoteDataSource(phone: '+920');
    expect((await load(source, 'sim-driver-1'))?.phone, '+920');
  });

  test('answers after the latency', () {
    fakeAsync((async) {
      final source = SimulatedDriverDirectoryRemoteDataSource();
      var done = false;
      source.getDriver('sim-driver-1').then((_) => done = true);
      async.elapse(const Duration(milliseconds: 299));
      expect(done, isFalse);
      async.elapse(const Duration(milliseconds: 1));
      expect(done, isTrue);
    });
  });
}
