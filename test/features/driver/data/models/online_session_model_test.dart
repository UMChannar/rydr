import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/features/driver/data/models/online_session_model.dart';
import 'package:rydr/features/driver/domain/entities/online_session.dart';

void main() {
  final closed = OnlineSession(
    start: DateTime.utc(2026, 11, 28, 9),
    end: DateTime.utc(2026, 11, 28, 13),
  );

  test('round-trips a closed session through an entity and a map', () {
    final model = OnlineSessionModel.fromEntity(closed);
    expect(model.toMap(), {
      'startedAt': DateTime.utc(2026, 11, 28, 9).millisecondsSinceEpoch,
      'endedAt': DateTime.utc(2026, 11, 28, 13).millisecondsSinceEpoch,
    });
    expect(OnlineSessionModel.fromMap(model.toMap()).toEntity(), closed);
  });

  test('an open session has no end', () {
    final open = OnlineSession(start: DateTime.utc(2026, 11, 28, 9));
    final model = OnlineSessionModel.fromEntity(open);
    expect(model.isOpen, isTrue);
    expect(OnlineSessionModel.fromMap(model.toMap()).toEntity(), open);
    expect(model.closedAt(5).isOpen, isFalse);
  });

  test('a malformed map throws a ServerException', () {
    expect(
      () => OnlineSessionModel.fromMap(const {'endedAt': 1}),
      throwsA(isA<ServerException>()),
    );
    expect(
      () => OnlineSessionModel.fromMap(const {'startedAt': 'x'}),
      throwsA(isA<ServerException>()),
    );
  });
}
