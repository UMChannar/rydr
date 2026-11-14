import 'package:equatable/equatable.dart';
import 'package:rydr/features/ride/domain/entities/rider_tag.dart';

final class RateRiderParams extends Equatable {
  const RateRiderParams({
    required this.rideId,
    required this.driverId,
    required this.stars,
    this.tags = const {},
  });
  final String rideId;

  /// The driver giving the rating; must be the ride's driver.
  final String driverId;
  final int stars;
  final Set<RiderTag> tags;

  @override
  List<Object?> get props => [rideId, driverId, stars, tags];

  @override
  String toString() => 'RateRiderParams(redacted)';
}
