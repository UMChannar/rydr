import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

final class SearchPlacesParams extends Equatable {
  const SearchPlacesParams({required this.query, required this.near});

  final String query;

  /// Results are biased towards (and sorted by distance from) this point.
  final Coordinates near;

  @override
  List<Object?> get props => [query, near];

  @override
  String toString() => 'SearchPlacesParams(redacted)';
}
