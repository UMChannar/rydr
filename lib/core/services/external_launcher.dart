import 'package:rydr/core/services/coordinates.dart';

/// Hands the user over to another app. Both calls return false when no app
/// could be opened, so callers can show a message instead of failing silently.
abstract interface class ExternalLauncher {
  Future<bool> dial(String number);

  Future<bool> openDirections(Coordinates destination);
}
