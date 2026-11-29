import 'package:equatable/equatable.dart';

/// A stretch of time a driver was online, in UTC. [end] is null while the
/// driver is still online.
final class OnlineSession extends Equatable {
  const OnlineSession({required this.start, this.end});

  final DateTime start;
  final DateTime? end;

  @override
  List<Object?> get props => [start, end];
}
