import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/distance_unit.dart';

/// A distance split into the number text and its unit, so the UI can add the
/// localized unit label.
final class FormattedDistance extends Equatable {
  const FormattedDistance(this.amount, this.unit);

  final String amount;
  final DistanceUnit unit;

  @override
  List<Object?> get props => [amount, unit];
}
