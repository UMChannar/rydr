import 'dart:async';
import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:rydr/core/error/auth_error_codes.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/storage/secure_storage_service.dart';
import 'package:rydr/core/utils/clock.dart';
import 'package:rydr/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rydr/features/auth/data/models/auth_user_model.dart';
import 'package:rydr/features/auth/data/models/otp_challenge_model.dart';
import 'package:uuid/uuid.dart';

/// Stand-in for Firebase phone auth. Any valid number gets [demoCode]; the
/// session survives restarts through secure storage. Swapping to Firebase
/// only changes the DI registration.
class SimulatedAuthRemoteDataSource
    implements AuthRemoteDataSource, Disposable {
  SimulatedAuthRemoteDataSource({
    required this._secureStorage,
    required this._clock,
    this.latency = const Duration(milliseconds: 800),
  });

  static const demoCode = '123456';
  static const codeTtl = Duration(minutes: 5);
  static const maxAttempts = 5;

  static final _e164 = RegExp(r'^\+\d{8,15}$');

  final SecureStorageService _secureStorage;
  final Clock _clock;
  final Duration latency;
  final _controller = StreamController<AuthUserModel?>.broadcast();
  final _uuid = const Uuid();

  _PendingChallenge? _pending;
  AuthUserModel? _current;
  bool _loaded = false;
  Future<AuthUserModel?>? _loading;
  int _writes = 0;

  @override
  Stream<AuthUserModel?> authStateChanges() async* {
    // A failed first read is forwarded as an error event so the generator
    // survives and still relays later sign-ins.
    try {
      yield await _currentUser();
    } catch (e, st) {
      yield* Stream<AuthUserModel?>.error(e, st);
    }
    yield* _controller.stream;
  }

  @override
  Future<OtpChallengeModel> sendOtp(String e164PhoneNumber) async {
    await _simulateLatency();
    if (!_e164.hasMatch(e164PhoneNumber)) {
      throw const AuthException(code: AuthErrorCodes.invalidPhoneNumber);
    }
    final id = _uuid.v4();
    _pending = _PendingChallenge(
      id: id,
      phoneNumber: e164PhoneNumber,
      createdAt: _clock.now(),
    );
    return OtpChallengeModel(verificationId: id, demoCode: demoCode);
  }

  @override
  Future<AuthUserModel> verifyOtp({
    required String verificationId,
    required String code,
  }) async {
    await _simulateLatency();
    final pending = _pending;
    if (pending == null ||
        pending.id != verificationId ||
        _clock.now().difference(pending.createdAt) > codeTtl) {
      throw const AuthException(code: AuthErrorCodes.sessionExpired);
    }
    if (pending.attempts >= maxAttempts) {
      throw const AuthException(code: AuthErrorCodes.tooManyRequests);
    }
    if (code != demoCode) {
      pending.attempts++;
      throw AuthException(
        code: pending.attempts >= maxAttempts
            ? AuthErrorCodes.tooManyRequests
            : AuthErrorCodes.invalidCode,
      );
    }
    final user = AuthUserModel(
      uid: _uuid.v5(Namespace.url.value, pending.phoneNumber),
      phoneNumber: pending.phoneNumber,
    );
    await _secureStorage.write(
      SecureStorageKeys.simulatedAuthSession,
      jsonEncode(user.toMap()),
    );
    _pending = null;
    _setCurrent(user);
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    await _simulateLatency();
    await _secureStorage.delete(SecureStorageKeys.simulatedAuthSession);
    _setCurrent(null);
    _pending = null;
    _controller.add(null);
  }

  @override
  FutureOr<void> onDispose() => _controller.close();

  Future<void> _simulateLatency() => Future<void>.delayed(latency);

  void _setCurrent(AuthUserModel? user) {
    _writes++;
    _current = user;
    _loaded = true;
  }

  Future<AuthUserModel?> _currentUser() {
    if (_loaded) return Future.value(_current);
    return _loading ??= _load().whenComplete(() => _loading = null);
  }

  Future<AuthUserModel?> _load() async {
    final writesAtStart = _writes;
    try {
      final loaded = await _loadSession();
      // A sign-in or sign-out during the read is newer than what we read.
      if (_writes != writesAtStart) return _current;
      _current = loaded;
      _loaded = true;
      return loaded;
    } catch (_) {
      if (_writes != writesAtStart) return _current;
      rethrow;
    }
  }

  Future<AuthUserModel?> _loadSession() async {
    final raw = await _secureStorage.read(
      SecureStorageKeys.simulatedAuthSession,
    );
    if (raw == null) return null;
    try {
      return AuthUserModel.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      await _secureStorage.delete(SecureStorageKeys.simulatedAuthSession);
      return null;
    } on TypeError {
      await _secureStorage.delete(SecureStorageKeys.simulatedAuthSession);
      return null;
    }
  }
}

class _PendingChallenge {
  _PendingChallenge({
    required this.id,
    required this.phoneNumber,
    required this.createdAt,
  });

  final String id;
  final String phoneNumber;
  final DateTime createdAt;
  int attempts = 0;
}
