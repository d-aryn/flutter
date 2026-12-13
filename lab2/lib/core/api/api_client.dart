import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

/// The only class that talks to the wire. Every call goes
/// [_send] (headers, timeout, no-connection mapping, debug log) →
/// [_check] (status → [ApiException]) → [_decode] (body → JSON).
///
/// Repositories get decoded JSON, never an `http.Response`; they never see
/// the token — it is added here when a [SecureStore] is given.
class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    this._store,
    this.timeout = defaultTimeout,
  });

  /// The one place to change the timeout.
  static const defaultTimeout = Duration(seconds: 10);

  final http.Client _client;
  final SecureStore? _store;
  final String host;
  final Duration timeout;

  Uri uri(String path, [Map<String, String>? query]) =>
      Uri.https(host, path, query);

  Future<dynamic> get(String path, [Map<String, String>? query]) async {
    final r = await _send('GET', uri(path, query));
    return _decode(r);
  }

  /// POST → (status, json): the repository checks it got 201 / 200.
  Future<({int status, dynamic json})> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final r = await _send('POST', uri(path), body);
    return (status: r.statusCode, json: _decode(r));
  }

  Future<({int status, dynamic json})> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final r = await _send('PUT', uri(path), body);
    return (status: r.statusCode, json: _decode(r));
  }

  /// DELETE → the status; 204 has no body to decode.
  Future<int> delete(String path) async {
    final r = await _send('DELETE', uri(path));
    return r.statusCode;
  }

  Future<Map<String, String>> _headers({required bool json}) async {
    final token = await _store?.readToken();
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json; charset=utf-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<http.Response> _send(
    String method,
    Uri uri, [
    Map<String, dynamic>? body,
  ]) async {
    final request = http.Request(method, uri)
      ..headers.addAll(await _headers(json: body != null));
    if (body != null) request.body = jsonEncode(body);

    final watch = Stopwatch()..start();
    final http.Response r;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      r = await http.Response.fromStream(streamed).timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    if (kDebugMode) {
      // method, path, status, time — never the headers: the token is there.
      log(
        '$method ${uri.path} → ${r.statusCode} '
        '(${watch.elapsedMilliseconds} ms)',
        name: 'api',
      );
    }
    _check(r);
    return r;
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s >= 200 && s < 300) return;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw NotFoundException(r.request?.url.path);
    if (s >= 400 && s < 500) throw BadRequestException(s, _message(r));
    if (s >= 500) throw ServerException(s);
    throw BadResponseException('${r.request?.url.path}: status $s');
  }

  /// The server's own explanation of a 4xx, if it sent one.
  String? _message(http.Response r) {
    try {
      final json = jsonDecode(r.body);
      if (json is Map<String, dynamic> && json['message'] is String) {
        return json['message'] as String;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  dynamic _decode(http.Response r) {
    if (r.body.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(r.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('${r.request?.url.path}: ${e.message}');
    }
  }
}
