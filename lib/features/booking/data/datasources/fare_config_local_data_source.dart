import 'package:rydr/features/booking/data/models/fare_config_model.dart';

abstract interface class FareConfigLocalDataSource {
  /// The cached config, or null unless every ride type is stored. Throws
  /// [CacheException].
  Future<FareConfigModel?> read();

  /// Replaces the cached rates of the ride types in [config]. Throws
  /// [CacheException].
  Future<void> save(FareConfigModel config);
}
