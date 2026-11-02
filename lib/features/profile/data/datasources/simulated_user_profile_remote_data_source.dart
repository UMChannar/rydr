import 'dart:async';
import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';

/// Stand-in for the Firestore `users/{uid}` document. Profiles are kept in
/// secure storage so they survive restarts and sign-out. Swapping to Firebase
/// only changes the DI registration.
class SimulatedUserProfileRemoteDataSource
    implements UserProfileRemoteDataSource, Disposable {
  SimulatedUserProfileRemoteDataSource({
    required this._secureStorage,
    this.latency = const Duration(milliseconds: 800),
  });

  final SecureStorageService _secureStorage;
  final Duration latency;
  final _changes = StreamController<String>.broadcast();

  @override
  Stream<UserProfileModel?> watchProfile(String uid) {
    late final StreamController<UserProfileModel?> controller;
    StreamSubscription<String>? changes;

    // Each read takes a ticket; only the newest read may emit, so a slow
    // older read can never land after a newer one with a stale value.
    var latest = 0;

    Future<void> emitCurrent() async {
      final ticket = ++latest;
      try {
        final profile = await _read(uid);
        if (ticket == latest && !controller.isClosed) controller.add(profile);
      } catch (e, st) {
        // An error event keeps the stream open for later changes.
        if (ticket == latest && !controller.isClosed) {
          controller.addError(e, st);
        }
      }
    }

    controller = StreamController<UserProfileModel?>(
      // Subscribed before the first read so a write during the read is not
      // missed.
      onListen: () {
        changes = _changes.stream
            .where((changed) => changed == uid)
            .listen((_) => emitCurrent());
        emitCurrent();
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Future<void> setRole(String uid, UserRole role) async {
    await Future<void>.delayed(latency);
    final profiles = await _readAll();
    if (_parse(profiles[uid])?.role != null) {
      throw const ServerException('Role already set');
    }
    profiles[uid] = UserProfileModel(uid: uid, role: role).toMap();
    await _secureStorage.write(
      SecureStorageKeys.simulatedUserProfiles,
      jsonEncode(profiles),
    );
    if (!_changes.isClosed) _changes.add(uid);
  }

  @override
  FutureOr<void> onDispose() => _changes.close();

  Future<UserProfileModel?> _read(String uid) async {
    await Future<void>.delayed(latency);
    return _parse((await _readAll())[uid]);
  }

  UserProfileModel? _parse(Object? raw) {
    if (raw == null) return null;
    try {
      return UserProfileModel.fromMap(raw as Map<String, dynamic>);
    } on FormatException {
      throw const ServerException('Malformed user profile');
    } on TypeError {
      throw const ServerException('Malformed user profile');
    }
  }

  Future<Map<String, dynamic>> _readAll() async {
    final raw = await _secureStorage.read(
      SecureStorageKeys.simulatedUserProfiles,
    );
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.of(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      throw const ServerException('Malformed user profiles');
    } on TypeError {
      throw const ServerException('Malformed user profiles');
    }
  }
}
