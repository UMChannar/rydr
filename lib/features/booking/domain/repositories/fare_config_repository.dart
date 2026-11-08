import 'package:rydr/core/error/result.dart';
import 'package:rydr/features/booking/domain/entities/fare_config.dart';

abstract interface class FareConfigRepository {
  /// The ride type rates: cached ones first, refreshed in the background.
  Future<Result<FareConfig>> getFareConfig();
}
