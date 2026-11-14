import 'package:equatable/equatable.dart';
import 'package:rydr/core/services/coordinates.dart';

final class RouteParams extends Equatable {
  const RouteParams({required this.from, required this.to});

  final Coordinates from;
  final Coordinates to;

  @override
  List<Object?> get props => [from, to];

  /// Omits the points on purpose: a location is personal data.
  @override
  String toString() => 'RouteParams(redacted)';
}
