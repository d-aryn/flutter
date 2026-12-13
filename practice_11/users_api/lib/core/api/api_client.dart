import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// The only place that talks to the wire. Every call goes through
/// [_send] (timeout + no-connection mapping) and [_check] (status mapping).
class ApiClient {
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  final http.Client _client;
  final String host;

  static const _timeout = Duration(seconds: 10);

  Map<String, String> get headers => const {'Accept': 'application/json'};

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, path, query);

  Future<http.Response> get(Uri uri) =>
      _send(() => _client.get(uri, headers: headers));

  Future<http.Response> post(Uri uri, Map<String, dynamic> body) => _send(
    () => _client.post(
      uri,
      headers: {...headers, 'Content-Type': 'application/json'},
      body: jsonEncode(body),
    ),
  );

  dynamic decode(http.Response r) => _decode(r);

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final http.Response r;
    try {
      r = await call().timeout(_timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    if (kDebugMode) {
      log(
        '${r.request?.method} ${r.request?.url} → ${r.statusCode} '
        '(${r.bodyBytes.length} bytes)',
        name: 'api',
      );
    }
    _check(r);
    return r;
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('${r.request?.url}: ${e.message}');
    }
  }
}
