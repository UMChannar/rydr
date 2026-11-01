/// Thrown by datasources. The message is for developers only: it must never
/// contain PII and is never shown in the UI.
sealed class AppException implements Exception {
  const AppException([this.message]);

  final String? message;

  @override
  String toString() => '$runtimeType(${message ?? ''})';
}

final class ServerException extends AppException {
  const ServerException([super.message]);
}

final class CacheException extends AppException {
  const CacheException([super.message]);
}

final class NetworkException extends AppException {
  const NetworkException([super.message]);
}

final class AuthException extends AppException {
  const AuthException({String? message, this.code}) : super(message);

  final String? code;
}
