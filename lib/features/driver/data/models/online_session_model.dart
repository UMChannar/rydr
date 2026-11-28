import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';

/// A `drivers/{driverId}/sessions/{id}` document: when a driver went online
/// and, once offline again, when they stopped.
class OnlineSessionModel {
  const OnlineSessionModel({required this.startedAtMs, this.endedAtMs});

  factory OnlineSessionModel.fromEntity(OnlineSession session) =>
      OnlineSessionModel(
        startedAtMs: session.start.toUtc().millisecondsSinceEpoch,
        endedAtMs: session.end?.toUtc().millisecondsSinceEpoch,
      );

  /// Throws a `ServerException` when the document is malformed.
  factory OnlineSessionModel.fromMap(Map<String, Object?> map) {
    try {
      return OnlineSessionModel(
        startedAtMs: map['startedAt']! as int,
        endedAtMs: map['endedAt'] as int?,
      );
    } on Object {
      throw const ServerException('Malformed online session');
    }
  }

  /// UTC milliseconds.
  final int startedAtMs;

  /// UTC milliseconds; null while the session is open.
  final int? endedAtMs;

  bool get isOpen => endedAtMs == null;

  OnlineSessionModel closedAt(int endedAtMs) =>
      OnlineSessionModel(startedAtMs: startedAtMs, endedAtMs: endedAtMs);

  OnlineSession toEntity() => OnlineSession(
    start: DateTime.fromMillisecondsSinceEpoch(startedAtMs, isUtc: true),
    end: endedAtMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(endedAtMs!, isUtc: true),
  );

  Map<String, Object?> toMap() => {
    'startedAt': startedAtMs,
    'endedAt': endedAtMs,
  };
}
