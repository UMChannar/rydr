import 'package:rydr/core/services/coordinates.dart';

/// Encodes points in the Google encoded polyline format, the inverse of
/// `PolylineDecoder`. [precision] 6 matches OSRM's `polyline6`.
abstract final class PolylineEncoder {
  static String encode(List<Coordinates> points, {int precision = 6}) {
    final factor = _pow10(precision);
    final buffer = StringBuffer();
    var lat = 0;
    var lng = 0;
    for (final point in points) {
      final nextLat = (point.latitude * factor).round();
      final nextLng = (point.longitude * factor).round();
      _writeValue(buffer, nextLat - lat);
      _writeValue(buffer, nextLng - lng);
      lat = nextLat;
      lng = nextLng;
    }
    return buffer.toString();
  }

  static void _writeValue(StringBuffer buffer, int delta) {
    var value = delta < 0 ? ~(delta << 1) : delta << 1;
    while (value >= 0x20) {
      buffer.writeCharCode((0x20 | (value & 0x1f)) + 63);
      value >>= 5;
    }
    buffer.writeCharCode(value + 63);
  }

  static int _pow10(int exponent) {
    var result = 1;
    for (var i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }
}
