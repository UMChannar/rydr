/// Animation durations. Keep them within 200-350 ms, and skip them under
/// reduced motion.
abstract final class AppMotion {
  /// Swapping one piece of content for another in place.
  static const Duration contentSwitch = Duration(milliseconds: 250);

  /// Not an animation: how long a button that replaces other content stays
  /// inactive, so a tap aimed at what was there before cannot trigger it. It
  /// applies under reduced motion too.
  static const Duration tapGuard = Duration(milliseconds: 450);
}
