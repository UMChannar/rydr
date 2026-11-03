import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:rydr/core/error/exceptions.dart';

/// GETs JSON with an identifying User-Agent and a timeout, and turns every
/// failure into an [AppException]. Messages never include the URI, query or
/// body: they can hold a rider's search text or location.
class JsonHttpClient {
  const JsonHttpClient(
    this._client, {
    required this.userAgent,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final String userAgent;
  final Duration timeout;

  Future<Object?> getJson(Uri uri) async {
    final http.Response response;
    try {
      response = await _client
          .get(uri, headers: {'User-Agent': userAgent})
          .timeout(timeout);
    } on TimeoutException {
      throw const NetworkException('Request timed out');
    } on SocketException {
      throw const NetworkException('No connection');
    } on http.ClientException {
      throw const NetworkException('Request failed');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException('HTTP ${response.statusCode}');
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ServerException('Invalid JSON');
    }
  }
}
