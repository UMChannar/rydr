import 'package:flutter_test/flutter_test.dart';
import 'package:rydr/core/error/exceptions.dart';

void main() {
  test('toString includes the type and message', () {
    expect(const ServerException('x').toString(), 'ServerException(x)');
    expect(const CacheException().toString(), 'CacheException()');
  });

  test('AuthException takes named message and code', () {
    const e = AuthException(message: 'm', code: 'c');

    expect(e.message, 'm');
    expect(e.code, 'c');
    expect(e.toString(), 'AuthException(m)');
  });
}
