import 'package:rydr/core/storage/secure_storage_service.dart';

class FakeSecureStorage implements SecureStorageService {
  final Map<String, String> values = {};

  int readCount = 0;
  Object? readError;
  Future<void>? readGate;
  Object? writeError;

  @override
  Future<String?> read(String key) async {
    readCount++;
    final value = values[key];
    final gate = readGate;
    if (gate != null) await gate;
    final error = readError;
    if (error != null) throw error;
    return value;
  }

  @override
  Future<void> write(String key, String value) async {
    final error = writeError;
    if (error != null) throw error;
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> deleteAll() async => values.clear();
}
