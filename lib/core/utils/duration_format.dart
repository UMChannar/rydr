/// A clock reading such as `2:05`: whole minutes, then two-digit seconds.
/// Negative durations read as `0:00`.
String formatClock(Duration duration) {
  final totalSeconds = duration.isNegative ? 0 : duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
