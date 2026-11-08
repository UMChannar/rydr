import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';
import 'package:rydr/features/booking/domain/entities/ride_type_rate.dart';
import 'package:rydr/features/profile/domain/entities/ride_type.dart';

/// The ride type rates as stored (SQLite rows) or served (config document).
/// Amounts are int paisa. May hold only some ride types; [toEntity] fills the
/// rest from [FareConfig.defaults].
class FareConfigModel extends Equatable {
  const FareConfigModel(this.rates);

  /// One row per ride type, as written by [toRows]. Rows of unknown ride
  /// types are skipped; a bad value throws [CacheException].
  factory FareConfigModel.fromRows(List<Map<String, Object?>> rows) {
    final rates = <RideType, RideTypeRate>{};
    for (final row in rows) {
      final type = _typeNamed(row['ride_type']);
      if (type == null) continue;
      rates[type] = _rate(
        row['base_fare'],
        row['per_km'],
        row['per_minute'],
        row['minimum_fare'],
        () => const CacheException('Invalid stored fare config'),
      );
    }
    return FareConfigModel(rates);
  }

  /// The config document: `{bike|economy|comfort: {baseFare, perKm,
  /// perMinute, minimumFare}}`. Unknown keys are skipped; a bad or missing
  /// field throws [ServerException].
  factory FareConfigModel.fromMap(Map<String, Object?> map) {
    final rates = <RideType, RideTypeRate>{};
    for (final entry in map.entries) {
      final type = _typeNamed(entry.key);
      final value = entry.value;
      if (type == null || value is! Map) continue;
      rates[type] = _rate(
        value['baseFare'],
        value['perKm'],
        value['perMinute'],
        value['minimumFare'],
        () => const ServerException('Invalid fare config'),
      );
    }
    return FareConfigModel(rates);
  }

  factory FareConfigModel.fromEntity(FareConfig config) =>
      FareConfigModel(config.rates);

  final Map<RideType, RideTypeRate> rates;

  bool get isComplete => RideType.values.every(rates.containsKey);

  List<Map<String, Object?>> toRows(DateTime updatedAt) => [
    for (final MapEntry(:key, :value) in rates.entries)
      {
        'ride_type': key.name,
        'base_fare': value.baseFare,
        'per_km': value.perKm,
        'per_minute': value.perMinute,
        'minimum_fare': value.minimumFare,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      },
  ];

  FareConfig toEntity() => FareConfig({
    for (final type in RideType.values)
      type: rates[type] ?? FareConfig.defaults.rateFor(type),
  });

  static RideType? _typeNamed(Object? name) {
    for (final type in RideType.values) {
      if (type.name == name) return type;
    }
    return null;
  }

  static RideTypeRate _rate(
    Object? baseFare,
    Object? perKm,
    Object? perMinute,
    Object? minimumFare,
    AppException Function() invalid,
  ) {
    if (baseFare is! int ||
        perKm is! int ||
        perMinute is! int ||
        minimumFare is! int ||
        baseFare < 0 ||
        perKm < 0 ||
        perMinute < 0 ||
        minimumFare < 0) {
      throw invalid();
    }
    return RideTypeRate(
      baseFare: baseFare,
      perKm: perKm,
      perMinute: perMinute,
      minimumFare: minimumFare,
    );
  }

  @override
  List<Object?> get props => [rates];
}
