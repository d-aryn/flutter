import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';

class _MemoryStore implements SecureStore {
  _MemoryStore([this.token]);
  String? token;

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> saveToken(String t) async => token = t;
  @override
  Future<void> clear() async => token = null;
}

ApiClient _client(MockClientHandler handler, {SecureStore? store}) =>
    ApiClient(MockClient(handler), host: 'example.test', store: store);

void main() {
  group('ApiClient status mapping', () {
    test('404 → NotFoundException', () {
      final api = _client((_) async => http.Response('{}', 404));
      expect(api.get('/x'), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException with the status', () {
      final api = _client((_) async => http.Response('oops', 500));
      expect(
        api.get('/x'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('401 → UnauthorizedException', () {
      final api = _client((_) async => http.Response('', 401));
      expect(api.get('/x'), throwsA(isA<UnauthorizedException>()));
    });

    test('400 keeps the server message', () {
      final api = _client(
        (_) async => http.Response('{"message":"Invalid credentials"}', 400),
      );
      expect(
        api.post('/auth/login', {}),
        throwsA(
          isA<BadRequestException>().having(
            (e) => e.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    });

    test('SocketException → NoConnectionException', () {
      final api = _client((_) => throw const SocketException('no route'));
      expect(api.get('/x'), throwsA(isA<NoConnectionException>()));
    });

    test('a body that is not JSON → BadResponseException', () {
      final api = _client((_) async => http.Response('<html>', 200));
      expect(api.get('/x'), throwsA(isA<BadResponseException>()));
    });
  });

  test('a server that never answers → NoConnectionException after the '
      'timeout', () {
    fakeAsync((async) {
      final never = Completer<http.Response>();
      final api = _client((_) => never.future);
      Object? error;
      api.get('/x').catchError((Object e) => error = e);
      async.elapse(ApiClient.defaultTimeout - const Duration(seconds: 1));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<NoConnectionException>());
    });
  });

  test(
    'the Bearer header comes from the store; JSON body is encoded',
    () async {
      late http.Request seen;
      final api = _client((r) async {
        seen = r;
        return http.Response('{"id":"1"}', 201);
      }, store: _MemoryStore('t0k3n'));

      final r = await api.post('/shelf', {'title': 'Dune'});

      expect(r.status, 201);
      expect(seen.method, 'POST');
      expect(seen.url.scheme, 'https');
      expect(seen.headers['Authorization'], 'Bearer t0k3n');
      expect(seen.headers['Content-Type'], startsWith('application/json'));
      expect(jsonDecode(seen.body), {'title': 'Dune'});
    },
  );

  test('no store → no Authorization header', () async {
    late http.Request seen;
    final api = _client((r) async {
      seen = r;
      return http.Response('[]', 200);
    });
    await api.get('/search.json');
    expect(seen.headers.containsKey('Authorization'), isFalse);
  });
}
