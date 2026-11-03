import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rydr/core/error/exceptions.dart';
import 'package:rydr/core/network/json_http_client.dart';

void main() {
  final uri = Uri.parse('https://example.test/api?q=secret-query');

  JsonHttpClient clientFor(
    MockClientHandler handler, {
    Duration timeout = const Duration(seconds: 10),
  }) => JsonHttpClient(
    MockClient(handler),
    userAgent: 'rydr-test/1.0',
    timeout: timeout,
  );

  test('sends the User-Agent and decodes a 2xx JSON body', () async {
    late http.Request seen;
    final client = clientFor((request) async {
      seen = request;
      return http.Response('{"a": [1, 2]}', 200);
    });

    final json = await client.getJson(uri);

    expect(json, {
      'a': [1, 2],
    });
    expect(seen.headers['User-Agent'], 'rydr-test/1.0');
    expect(seen.url, uri);
  });

  test('decodes UTF-8 bodies', () async {
    final client = clientFor(
      (_) async => http.Response.bytes(utf8.encode('{"n": "caf\u00e9"}'), 200),
    );

    expect(await client.getJson(uri), {'n': 'caf\u00e9'});
  });

  test('a non-2xx status is a ServerException', () async {
    final client = clientFor((_) async => http.Response('oops', 500));

    await expectLater(
      client.getJson(uri),
      throwsA(isA<ServerException>()),
    );
  });

  test('invalid JSON is a ServerException', () async {
    final client = clientFor((_) async => http.Response('not json', 200));

    await expectLater(
      client.getJson(uri),
      throwsA(isA<ServerException>()),
    );
  });

  test('ClientException and SocketException are NetworkExceptions', () async {
    final failing = clientFor(
      (_) async => throw http.ClientException('boom for secret-query', uri),
    );
    final offline = clientFor(
      (_) async => throw const SocketException('down'),
    );

    await expectLater(
      failing.getJson(uri),
      throwsA(isA<NetworkException>()),
    );
    await expectLater(
      offline.getJson(uri),
      throwsA(isA<NetworkException>()),
    );
  });

  test('other IOExceptions such as a failed TLS handshake are '
      'NetworkExceptions', () async {
    for (final error in [
      const HandshakeException('bad cert'),
      const HttpException('closed early'),
    ]) {
      final client = clientFor((_) async => throw error);

      await expectLater(
        client.getJson(uri),
        throwsA(isA<NetworkException>()),
      );
    }
  });

  test('a request that takes too long is a NetworkException', () async {
    final never = Completer<http.Response>();
    final client = clientFor(
      (_) => never.future,
      timeout: const Duration(milliseconds: 10),
    );

    await expectLater(
      client.getJson(uri),
      throwsA(isA<NetworkException>()),
    );
  });

  test('exception messages never contain the query', () async {
    final client = clientFor(
      (_) async => throw http.ClientException('boom for secret-query', uri),
    );

    try {
      await client.getJson(uri);
      fail('should throw');
    } on AppException catch (e) {
      expect(e.toString(), isNot(contains('secret-query')));
      expect(e.toString(), isNot(contains('example.test')));
    }
  });
}
