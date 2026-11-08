import 'package:equatable/equatable.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/utils/polyline_decoder.dart';
import 'package:rydr/features/booking/domain/entities/trip_route.dart';

class TripRouteModel extends Equatable {
  const TripRouteModel({
    required this.distanceMeters,
    required this.durationSeconds,
    required this.points,
  });

  /// Parses one entry of the `routes` list of an OSRM route response
  /// requested with `geometries=polyline6`. Metres and seconds are rounded to
  /// whole numbers.
  factory TripRouteModel.fromOsrmJson(Map<String, Object?> json) {
    final distance = json['distance'];
    final duration = json['duration'];
    final geometry = json['geometry'];
    if (distance is! num || duration is! num || geometry is! String) {
      throw const ServerException('Unexpected route response');
    }
    if (!distance.isFinite || !duration.isFinite) {
      throw const ServerException('Unexpected route response');
    }
    try {
      return TripRouteModel(
        distanceMeters: distance.round(),
        durationSeconds: duration.round(),
        points: PolylineDecoder.decode(geometry),
      );
    } on FormatException {
      throw const ServerException('Invalid route geometry');
    }
  }

  final int distanceMeters;
  final int durationSeconds;
  final List<Coordinates> points;

  TripRoute toEntity() => TripRoute(
    distanceMeters: distanceMeters,
    durationSeconds: durationSeconds,
    points: points,
  );

  @override
  List<Object?> get props => [distanceMeters, durationSeconds, points];
}
