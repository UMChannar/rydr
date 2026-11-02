import 'package:image_picker/image_picker.dart';
import 'package:rydr/core/services/photo_picker.dart';
import 'package:rydr/core/services/photo_source.dart';

/// The only place that talks to the image_picker plugin. The plugin resizes
/// and compresses the image, so no extra processing is needed.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 80,
    );
    return file?.path;
  }
}
