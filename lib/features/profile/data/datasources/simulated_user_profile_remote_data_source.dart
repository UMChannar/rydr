import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:path/path.dart' as p;
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/features/profile/data/datasources/user_profile_remote_data_source.dart';
import 'package:rydr/features/profile/data/models/user_profile_model.dart';
import 'package:rydr/features/profile/domain/entities/user_role.dart';
import 'package:uuid/uuid.dart';

/// Stand-in for the Firestore `users/{uid}` document. Profiles are kept in
/// secure storage so they survive restarts and sign-out. Swapping to Firebase
/// only changes the DI registration.
///
/// Profile photos are copied into the app documents folder. Only the file name
/// is stored; it becomes a `file://` URI when read, because the documents path
/// of an iOS app changes between installs and updates.
class SimulatedUserProfileRemoteDataSource
    implements UserProfileRemoteDataSource, Disposable {
  SimulatedUserProfileRemoteDataSource({
    required this._secureStorage,
    required this._documentsPath,
    this.latency = const Duration(milliseconds: 800),
  });

  final SecureStorageService _secureStorage;
  final Future<String> Function() _documentsPath;
  static const _photoFolder = 'profile_photos';
  String? _photosDir;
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
  Future<void> saveProfile(
    UserProfileModel profile, {
    String? newPhotoPath,
  }) async {
    await Future<void>.delayed(latency);
    final profiles = await _readAll();
    final stored = _parse(profiles[profile.uid]);
    final storedRole = stored?.role;
    if (storedRole == null || storedRole != profile.role) {
      throw const ServerException('Role mismatch');
    }

    final oldName = stored?.photoUrl;
    var photoName = oldName;
    File? copied;
    if (newPhotoPath != null) {
      final dir = Directory(await _photoDirectory());
      await dir.create(recursive: true);
      final safeUid = profile.uid.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final newName = '${safeUid}_${const Uuid().v4()}.jpg';
      copied = await File(newPhotoPath).copy(p.join(dir.path, newName));
      photoName = newName;
    }

    profiles[profile.uid] = UserProfileModel(
      uid: profile.uid,
      role: storedRole,
      name: profile.name,
      email: profile.email,
      photoUrl: photoName,
      driver: profile.driver,
    ).toMap();
    try {
      await _secureStorage.write(
        SecureStorageKeys.simulatedUserProfiles,
        jsonEncode(profiles),
      );
    } catch (_) {
      await _deleteQuietly(copied);
      rethrow;
    }

    if (copied != null && oldName != null) {
      await _deleteQuietly(
        File(p.join(p.dirname(copied.path), p.basename(oldName))),
      );
    }
    if (!_changes.isClosed) _changes.add(profile.uid);
  }

  @override
  FutureOr<void> onDispose() => _changes.close();

  Future<UserProfileModel?> _read(String uid) async {
    await Future<void>.delayed(latency);
    final profile = _parse((await _readAll())[uid]);
    final name = profile?.photoUrl;
    if (profile == null || name == null) return profile;
    final dir = await _photoDirectory();
    return profile.copyWith(
      photoUrl: Uri.file(p.join(dir, p.basename(name))).toString(),
    );
  }

  Future<void> _deleteQuietly(File? file) async {
    try {
      await file?.delete();
    } on FileSystemException {
      // A leftover photo is not worth failing the save.
    }
  }

  Future<String> _photoDirectory() async =>
      _photosDir ??= p.join(await _documentsPath(), _photoFolder);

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
