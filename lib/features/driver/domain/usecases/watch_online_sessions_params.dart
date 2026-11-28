import 'package:equatable/equatable.dart';

final class WatchOnlineSessionsParams extends Equatable {
  const WatchOnlineSessionsParams({
    required this.driverId,
    required this.since,
  });

  final String driverId;

  /// Sessions that ended before this instant are left out.
  final DateTime since;

  @override
  List<Object?> get props => [driverId, since];

  /// Hides the driver id.
  @override
  String toString() => 'WatchOnlineSessionsParams(redacted)';
}
