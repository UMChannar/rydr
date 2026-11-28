import 'package:equatable/equatable.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

/// A drop-off the rider went to, with the number of completed trips there.
final class TopDestination extends Equatable {
  const TopDestination({required this.place, required this.trips});

  /// The place of the most recent visit.
  final Place place;
  final int trips;

  @override
  List<Object?> get props => [place, trips];

  /// Omits the place on purpose: it is personal data.
  @override
  String toString() => 'TopDestination(trips: $trips)';
}
