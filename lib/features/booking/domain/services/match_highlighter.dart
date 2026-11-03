abstract final class MatchHighlighter {
  /// The first case-insensitive occurrence of [query] in [text] as
  /// `(start, end)` offsets into [text], or null when there is none.
  static (int start, int end)? firstMatch(String text, String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return null;
    final haystack = text.toLowerCase();
    // Lowercasing can change a string's length for a few scripts; offsets
    // would then not line up with [text].
    if (haystack.length != text.length) return null;
    final start = haystack.indexOf(needle);
    if (start < 0) return null;
    return (start, start + needle.length);
  }
}
