/// Rules for what the rider typed into a place search.
abstract final class PlaceQuery {
  static const int minLength = 2;

  /// Trims and collapses runs of whitespace.
  static String normalize(String raw) =>
      raw.trim().replaceAll(RegExp(r'\s+'), ' ');

  static bool isSearchable(String raw) => normalize(raw).length >= minLength;
}
