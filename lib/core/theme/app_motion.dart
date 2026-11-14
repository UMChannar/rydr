/// Animation durations. Keep them within 200-350 ms, and skip them under
/// reduced motion.
abstract final class AppMotion {
  /// Swapping one piece of content for another in place.
  static const Duration contentSwitch = Duration(milliseconds: 250);
}
