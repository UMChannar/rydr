import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/data/models/fare_config_model.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

void main() {
  final defaults = FareConfig.defaults;

  Map<String, Object?> doc(RideType type) {
    final rate = defaults.rateFor(type);
    return {
      'baseFare': rate.baseFare,
      'perKm': rate.perKm,
      'perMinute': rate.perMinute,
      'minimumFare': rate.minimumFare,
    };
  }

  test('rows round trip through the model', () {
    final model = FareConfigModel.fromEntity(defaults);

    final rows = model.toRows(DateTime.utc(2026, 11, 8));
    final back = FareConfigModel.fromRows(rows);

    expect(rows, hasLength(3));
    expect(
      rows.first['updated_at'],
      DateTime.utc(2026, 11, 8).millisecondsSinceEpoch,
    );
    expect(back, model);
    expect(back.isComplete, isTrue);
    expect(back.toEntity(), defaults);
  });

  test('rows of an unknown ride type are skipped', () {
    final rows = FareConfigModel.fromEntity(
      defaults,
    ).toRows(DateTime.utc(2026));
    final model = FareConfigModel.fromRows([
      ...rows,
      {...rows.first, 'ride_type': 'helicopter'},
    ]);

    expect(model.rates.keys, unorderedEquals(RideType.values));
  });

  test('a row with a bad value is a CacheException', () {
    final row = FareConfigModel.fromEntity(
      defaults,
    ).toRows(DateTime.utc(2026)).first;

    expect(
      () => FareConfigModel.fromRows([
        {...row, 'per_km': 'a lot'},
      ]),
      throwsA(isA<CacheException>()),
    );
  });

  test('parses the config document', () {
    final model = FareConfigModel.fromMap({
      for (final type in RideType.values) type.name: doc(type),
      'updatedAt': 'ignored',
    });

    expect(model.toEntity(), defaults);
  });

  test('a ride type missing from the document uses the default', () {
    final model = FareConfigModel.fromMap({
      'bike': {...doc(RideType.bike), 'baseFare': 1},
    });

    expect(model.isComplete, isFalse);
    final config = model.toEntity();
    expect(config.rateFor(RideType.bike).baseFare, 1);
    expect(
      config.rateFor(RideType.economy),
      defaults.rateFor(RideType.economy),
    );
  });

  test('a document with a missing or mistyped field is a ServerException', () {
    for (final entry in <Map<String, Object?>>[
      {'baseFare': 1, 'perKm': 1, 'perMinute': 1},
      {'baseFare': 1.5, 'perKm': 1, 'perMinute': 1, 'minimumFare': 1},
      {'baseFare': -1, 'perKm': 1, 'perMinute': 1, 'minimumFare': 1},
    ]) {
      expect(
        () => FareConfigModel.fromMap({'bike': entry}),
        throwsA(isA<ServerException>()),
      );
    }
  });

  test('toEntity keeps custom rates', () {
    const rate = RideTypeRate(
      baseFare: 1,
      perKm: 2,
      perMinute: 3,
      minimumFare: 4,
    );

    final config = const FareConfigModel({RideType.comfort: rate}).toEntity();

    expect(config.rateFor(RideType.comfort), rate);
  });
}
