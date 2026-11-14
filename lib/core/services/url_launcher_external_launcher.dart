import 'package:rydr/core/services/coordinates.dart';
import 'package:rydr/core/services/external_launcher.dart';
import 'package:rydr/core/utils/app_logger.dart';
import 'package:url_launcher/url_launcher.dart';

typedef LaunchUri = Future<bool> Function(Uri uri, LaunchMode mode);

/// The only place that talks to the url_launcher plugin. It never calls
/// `canLaunchUrl`, so iOS needs no `LSApplicationQueriesSchemes` entry.
class UrlLauncherExternalLauncher implements ExternalLauncher {
  UrlLauncherExternalLauncher({required this._logger, LaunchUri? launch})
    : _launch = launch ?? _defaultLaunch;

  final AppLogger _logger;
  final LaunchUri _launch;

  static final _phonePattern = RegExp(r'^\+?\d{1,15}$');

  static Future<bool> _defaultLaunch(Uri uri, LaunchMode mode) =>
      launchUrl(uri, mode: mode);

  @override
  Future<bool> dial(String number) {
    final cleaned = number.replaceAll(RegExp(r'[\s\-.()]'), '');
    if (!_phonePattern.hasMatch(cleaned)) return Future.value(false);
    return _open(Uri(scheme: 'tel', path: cleaned));
  }

  @override
  Future<bool> openDirections(Coordinates destination) {
    final lat = destination.latitude.toStringAsFixed(6);
    final lng = destination.longitude.toStringAsFixed(6);
    return _open(
      Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&destination=$lat,$lng&travelmode=driving',
      ),
    );
  }

  Future<bool> _open(Uri uri) async {
    try {
      return await _launch(uri, LaunchMode.externalApplication);
    } catch (e) {
      _logger.warning('External launch failed: ${e.runtimeType}');
      return false;
    }
  }
}
