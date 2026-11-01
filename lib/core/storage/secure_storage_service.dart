import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:rydr/core/error/exceptions.dart';

abstract interface class SecureStorageService {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<void> deleteAll();
}

final class FlutterSecureStorageService implements SecureStorageService {
  const FlutterSecureStorageService(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) =>
      _wrap('read', () => _storage.read(key: key));

  @override
  Future<void> write(String key, String value) =>
      _wrap('write', () => _storage.write(key: key, value: value));

  @override
  Future<void> delete(String key) =>
      _wrap('delete', () => _storage.delete(key: key));

  @override
  Future<void> deleteAll() => _wrap('deleteAll', _storage.deleteAll);

  Future<T> _wrap<T>(String op, Future<T> Function() body) async {
    try {
      return await body();
    } on PlatformException {
      throw CacheException('Secure storage $op failed');
    }
  }
}

/// Keys for secure storage. Empty on purpose: the MVP stores nothing
/// sensitive because Firebase manages the session.
abstract final class SecureStorageKeys {}
