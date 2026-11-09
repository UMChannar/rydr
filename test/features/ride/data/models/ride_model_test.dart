import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/domain/entities/payment_method.dart';
import 'package:rydr/features/ride/data/models/ride_model.dart';
import 'package:rydr/features/ride/domain/entities/ride.dart';
import 'package:rydr/features/ride/domain/entities/ride_status.dart';

import '../../ride_fixtures.dart';

void main() {
  RideModel roundTrip(Ride ride) {
    final model = RideModel.fromEntity(ride);
    return RideModel.fromMap(model.id, model.toMap());
  }

  test('a cash ride survives the document round trip', () {
    expect(roundTrip(sampleRide).toEntity(), sampleRide);
  });

  test('a card ride keeps its brand and last four digits', () {
    final ride = Ride(
      id: sampleRide.id,
      status: RideStatus.cancelledByDriver,
      pickup: sampleRide.pickup,
      dropoff: sampleRide.dropoff,
      rideType: sampleRide.rideType,
      route: sampleRide.route,
      fare: sampleRide.fare,
      paymentMethod: const CardPayment(brand: 'Visa', last4: '4242'),
      requestedAt: sampleRide.requestedAt,
    );

    expect(roundTrip(ride).toEntity(), ride);
  });

  test('a new ride is requested, at the given time, in UTC', () {
    final model = RideModel.fromRequest(
      sampleRequest,
      id: sampleRideId,
      requestedAt: DateTime.utc(2026, 11, 8, 14),
    );

    expect(model.toEntity(), sampleRide);
  });

  test('money is stored in paisa and the id is not a field', () {
    final map = RideModel.fromEntity(sampleRide).toMap();

    expect(map.containsKey('id'), isFalse);
    expect((map['fare']! as Map<String, Object?>)['total'], 52000);
    expect(map['status'], 'requested');
    expect(map['paymentMethod'], {'type': 'cash'});
    expect(
      map['requestedAt'],
      DateTime.utc(2026, 11, 8, 14).millisecondsSinceEpoch,
    );
  });

  group('a malformed document throws a ServerException', () {
    Map<String, Object?> doc() => RideModel.fromEntity(sampleRide).toMap();

    final cases = <String, Map<String, Object?> Function()>{
      'unknown status': () => doc()..['status'] = 'teleported',
      'missing fare': () => doc()..remove('fare'),
      'unknown payment': () => doc()..['paymentMethod'] = {'type': 'gold'},
      'money as text': () =>
          doc()..['fare'] = {...(doc()['fare']! as Map), 'total': '520'},
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      test(key, () {
        expect(
          () => RideModel.fromMap(sampleRideId, value()),
          throwsA(isA<ServerException>()),
        );
      });
    }
  });

  test('toString leaks nothing but the status', () {
    expect(RideModel.fromEntity(sampleRide).toString(), 'RideModel(requested)');
    expect(sampleRide.toString(), 'Ride(requested)');
    expect(sampleRequest.toString(), 'RideRequest(redacted)');
  });
}
