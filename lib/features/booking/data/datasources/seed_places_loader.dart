import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/booking/data/models/place_model.dart';

/// Reads the bundled demo places once and keeps them in memory.
class SeedPlacesLoader {
  SeedPlacesLoader(this._bundle);

  static const assetPath = 'assets/content/places.json';

  final AssetBundle _bundle;
  Future<List<PlaceModel>>? _places;

  Future<List<PlaceModel>> load() => _places ??= _read();

  Future<List<PlaceModel>> _read() async {
    try {
      final raw = jsonDecode(await _bundle.loadString(assetPath));
      return [
        for (final item in raw as List)
          PlaceModel.fromSeedJson(item as Map<String, Object?>),
      ];
    } on Object {
      _places = null;
      throw const CacheException('Could not read seeded places');
    }
  }
}
