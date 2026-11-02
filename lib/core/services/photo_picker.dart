import 'package:rydr/core/services/photo_source.dart';

abstract interface class PhotoPicker {
  /// The picked image file path, or null when the user cancelled.
  Future<String?> pick(PhotoSource source);
}
