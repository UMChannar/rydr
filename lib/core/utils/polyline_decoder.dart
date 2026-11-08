import 'package:rydr/core/services/coordinates.dart';

/// Decodes the Google encoded polyline format. OSRM uses [precision] 6 for
/// `geometries=polyline6`.
abstract final class PolylineDecoder {
  /// Throws a [FormatException] when [encoded] ends in the middle of a value
  /// or decodes outside the valid latitude and longitude range.
  static List<Coordinates> decode(String encoded, {int precision = 6}) {
    final factor = _pow10(precision);
    final points = <Coordinates>[];
    var index = 0;
    var lat = 0;
    var lng = 0;
    while (index < encoded.length) {
      final dLat = _readValue(encoded, index);
      index = dLat.next;
      if (index >= encoded.length) {
        throw const FormatException('Truncated polyline');
      }
      final dLng = _readValue(encoded, index);
      index = dLng.next;
      lat += dLat.value;
      lng += dLng.value;
      final latitude = lat / factor;
      final longitude = lng / factor;
      if (latitude.abs() > 90 || longitude.abs() > 180) {
        throw const FormatException('Polyline out of range');
      }
      points.add(Coordinates(latitude, longitude));
    }
    return points;
  }

  static ({int value, int next}) _readValue(String encoded, int start) {
    var index = start;
    var result = 0;
    var shift = 0;
    while (true) {
      if (index >= encoded.length) {
        throw const FormatException('Truncated polyline');
      }
      final chunk = encoded.codeUnitAt(index++) - 63;
      if (chunk < 0 || chunk > 63) {
        throw const FormatException('Invalid polyline character');
      }
      result |= (chunk & 0x1f) << shift;
      shift += 5;
      if (chunk < 0x20) break;
      if (shift > 60) throw const FormatException('Polyline value too long');
    }
    final value = (result & 1) != 0 ? ~(result >> 1) : result >> 1;
    return (value: value, next: index);
  }

  static int _pow10(int exponent) {
    var result = 1;
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }
}
