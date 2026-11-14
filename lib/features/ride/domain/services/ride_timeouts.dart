abstract final class RideTimeouts {
  static const driverSearch = Duration(seconds: 60);
  static const driverResponse = Duration(seconds: 15);

  /// How long the driver waits at the pickup before waiting would cost
  /// extra. Shown to the rider only; nothing is charged.
  static const freeWaiting = Duration(minutes: 3);
}
