import 'package:rydr/features/booking/domain/entities/distance_unit.dart';
import 'package:rydr/features/booking/domain/entities/formatted_distance.dart';

abstract final class DistanceFormatter {
  /// Under 1 km: metres rounded to 10 (at least 10). 1 to 100 km: one decimal.
  /// 100 km and more: whole kilometres.
  static FormattedDistance format(double meters) {
    final safe = meters.isFinite && meters > 0 ? meters : 0.0;
    if (safe < 1000) {
      final rounded = ((safe / 10).round() * 10).clamp(10, 1000);
      if (rounded < 1000) {
        return FormattedDistance('$rounded', DistanceUnit.meters);
      }
    }
    final km = safe / 1000;
    final tenths = (km * 10).round() / 10;
    final amount = tenths >= 100 ? '${km.round()}' : tenths.toStringAsFixed(1);
    return FormattedDistance(amount, DistanceUnit.kilometers);
  }
}
