import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/failures.dart';
import 'package:rydr/features/booking/domain/entities/place.dart';

enum PlaceSearchStatus { initial, loading, success, empty, failure }

final class PlaceSearchState extends Equatable {
  const PlaceSearchState({
    this.status = PlaceSearchStatus.initial,
    this.query = '',
    this.results = const [],
    this.failure,
  });

  final PlaceSearchStatus status;

  /// The normalized text the results belong to.
  final String query;
  final List<Place> results;
  final Failure? failure;

  @override
  List<Object?> get props => [status, query, results, failure];

  @override
  String toString() => 'PlaceSearchState(${status.name})';
}
