import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

sealed class PlaceSearchEvent extends Equatable {
  const PlaceSearchEvent();
}

/// The text field changed. [near] is where results are biased.
final class PlaceSearchQueryChanged extends PlaceSearchEvent {
  const PlaceSearchQueryChanged(this.query, {required this.near});

  final String query;
  final Coordinates near;

  @override
  List<Object?> get props => [query, near];

  @override
  String toString() => 'PlaceSearchQueryChanged(redacted)';
}

final class PlaceSearchRetried extends PlaceSearchEvent {
  const PlaceSearchRetried();

  @override
  List<Object?> get props => [];
}
