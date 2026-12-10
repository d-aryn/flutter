import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only place that talks to the wire. Every call goes through
/// [_send] (headers + timeout + no-connection mapping) and [_check]
/// (status mapping). Callers get decoded JSON, never an http.Response —
/// so `package:http` stays in this file. Tests hand in a MockClient;
/// the app gets a real http.Client().
class ApiClient {
  ApiClient(
    this._store, {
    http.Client? client,
    this.host = 'jsonplaceholder.typicode.com',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final SecureStore _store;
  final String host;

  static const _timeout = Duration(seconds: 10);

  /// The repository never sees the token, the screen never sees the header.
  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, path, query);

  /// GET → decoded JSON body.
  Future<dynamic> getJson(Uri uri) async {
    final r = await _send(
      () async => _client.get(uri, headers: await _headers()),
    );
    return _decode(r);
  }

  /// POST a JSON body → status code and decoded JSON body.
  Future<({int status, dynamic json})> postJson(
    Uri uri,
    Map<String, dynamic> body,
  ) async {
    final r = await _send(
      () async => _client.post(
        uri,
        headers: {...await _headers(), 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    return (status: r.statusCode, json: _decode(r));
  }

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
      // method, url, status, size — never the headers (the token is there)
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
