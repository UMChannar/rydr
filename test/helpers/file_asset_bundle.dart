import 'dart:io';

import 'package:flutter/services.dart';

/// Serves bundled assets straight from the project folder, so tests read the
/// real files without a platform channel.
class FileAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
