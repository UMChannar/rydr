import 'package:rydr/features/booking/domain/entities/saved_place_kind.dart';

/// What a place search or map pick is for. The route path uses [pathSegment].
enum PlaceTarget {
  pickup,
  dropoff,
  home,
  work;

  String get pathSegment => name;

  SavedPlaceKind? get savedKind => switch (this) {
    PlaceTarget.home => SavedPlaceKind.home,
    PlaceTarget.work => SavedPlaceKind.work,
    _ => null,
  };

  static PlaceTarget? tryParse(String? value) {
    for (final target in values) {
      if (target.pathSegment == value) return target;
    }
    return null;
  }
}
