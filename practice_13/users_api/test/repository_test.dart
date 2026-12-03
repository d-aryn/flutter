import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/auth/login_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';
import 'package:users_api/features/users/users_model.dart';

import 'fixtures/user1_json.dart';

/// In-memory stand-in for the Keychain / Keystore.
class FakeSecureStore implements SecureStore {
  String? token;

  @override
  Future<void> saveToken(String t) async => token = t;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> clear() async => token = null;
}

/// No disk: real file I/O never completes inside fakeAsync.
class EmptyCache implements UsersCache {
  @override
  Future<void> save(List<User> list) async {}

  @override
  Future<List<User>?> load() async => null;
}

late Directory tmp;

UserRepository repoWith(
  MockClientHandler h, {
  SecureStore? store,
  UsersCache? cache,
}) => UserRepository(
  ApiClient(store ?? FakeSecureStore(), client: MockClient(h)),
  cache ?? UsersCache(directory: () async => tmp),
);

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  setUp(() => tmp = Directory.systemTemp.createTempSync('users_cache'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('fromJson / toJson round-trip', () {
    final u = User.fromJson(user1);
    expect(u.address.geo.lat, -37.3159);
    expect(u.company.name, 'Romaguera-Crona');
    expect(u.phoneDigits, '17707368031');
    final again = User.fromJson(u.toJson());
    expect(again, u);
    expect(again.toJson(), u.toJson());
  });

  test('getAll builds Uri.https and parses a list', () async {
    final repo = repoWith((req) async {
      expect(req.url.toString(), 'https://jsonplaceholder.typicode.com/users');
      expect(req.headers['Accept'], 'application/json');
      return http.Response(jsonEncode([user1]), 200);
    });
    final r = await repo.getAll();
    expect(r.items.single.name, 'Leanne Graham');
    expect(r.fromCache, isFalse);
  });

  test('no token → no Authorization header; token → Bearer', () async {
    final store = FakeSecureStore();
    final seen = <String?>[];
    final repo = repoWith((req) async {
      seen.add(req.headers['Authorization']);
      return http.Response(jsonEncode([user1]), 200);
    }, store: store);
    await repo.getAll();
    store.token = 'tok_42';
    await repo.getAll();
    expect(seen, [null, 'Bearer tok_42']);
  });

  test('AuthModel: 8+ chars → token saved; logout clears it', () async {
    final store = FakeSecureStore();
    final auth = AuthModel(store);
    expect(auth.signedIn, isFalse);
    await expectLater(
      auth.login('a@b.kz', 'short'),
      throwsA(isA<LoginException>()),
    );
    expect(store.token, isNull);
    await auth.login('a@b.kz', '12345678');
    expect(auth.signedIn, isTrue);
    expect(store.token, 'tok_${'a@b.kz'.hashCode}');
    await auth.logout();
    expect(auth.signedIn, isFalse);
    expect(store.token, isNull);
  });

  test('UsersCache: null before save, round trip after', () async {
    final cache = UsersCache(directory: () async => tmp);
    expect(await cache.load(), isNull);
    final u = User.fromJson(user1);
    await cache.save([u]);
    final back = await cache.load();
    expect(back, [u]);
    expect(back?.single.toJson(), u.toJson());
  });

  test('offline: saved list with fromCache; nothing saved → rethrow', () async {
    var online = true;
    final repo = repoWith((_) async {
      if (!online) throw const SocketException('airplane');
      return http.Response(jsonEncode([user1]), 200);
    });

    online = false;
    await expectLater(repo.getAll(), throwsA(isA<NoConnectionException>()));

    online = true;
    expect((await repo.getAll()).fromCache, isFalse);

    online = false;
    final r = await repo.getAll();
    expect(r.fromCache, isTrue);
    expect(r.items.single.name, 'Leanne Graham');
  });

  test('server errors are not hidden by the cache', () async {
    await UsersCache(directory: () async => tmp).save([User.fromJson(user1)]);
    expect(
      repoWith((_) async => http.Response('', 503)).getAll(),
      throwsA(isA<ServerException>()),
    );
  });

  test('404 → NotFoundException (status checked before body)', () {
    final repo = repoWith((_) async => http.Response('{}', 404));
    expect(repo.getById(999), throwsA(isA<NotFoundException>()));
  });

  test('401 / 5xx map to their exceptions', () {
    expect(
      repoWith((_) async => http.Response('', 401)).getAll(),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(
      repoWith((_) async => http.Response('', 503)).getAll(),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
    );
  });

  test('bad JSON and bad casts → BadResponseException', () {
    expect(
      repoWith((_) async => http.Response('<html>', 200)).getAll(),
      throwsA(isA<BadResponseException>()),
    );
    final broken = {...user1, 'id': '1'};
    expect(
      repoWith((_) async => http.Response(jsonEncode(broken), 200)).getById(1),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('SocketException and timeout → NoConnectionException', () {
    expect(
      repoWith((_) => throw const SocketException('no route')).getAll(),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('timeout after 10 s → NoConnectionException', () {
    fakeAsync((async) {
      final repo = repoWith(
        (_) => Completer<http.Response>().future,
        cache: EmptyCache(),
      );
      Object? error;
      repo.getAll().then<void>((_) {}, onError: (Object e) => error = e);
      async.elapse(const Duration(seconds: 9));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<NoConnectionException>());
    });
  });

  test('create POSTs JSON, expects 201, returns server id', () async {
    var calls = 0;
    final repo = repoWith((req) async {
      calls++;
      expect(req.method, 'POST');
      expect(req.headers['Content-Type'], startsWith('application/json'));
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body, 'id': 11}), 201);
    });
    final model = UsersModel(repo);
    final first = model.add(name: 'Daryn', username: 'daryn', email: 'd@x.kz');
    final second = model.add(name: 'Daryn', username: 'daryn', email: 'd@x.kz');
    expect(await first, isTrue);
    expect(await second, isFalse);
    expect(calls, 1);
    expect(model.items.first.id, 11);
  });

  test('UsersModel stores the error and recovers on retry', () async {
    var fail = true;
    final model = UsersModel(
      repoWith((_) async {
        if (fail) throw const SocketException('down');
        return http.Response(jsonEncode([user1]), 200);
      }),
    );
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    fail = false;
    await model.load();
    expect(model.error, isNull);
    expect(model.items, hasLength(1));
    expect(model.fromCache, isFalse);
    fail = true;
    await model.load(); // offline again, but now there is a saved list
    expect(model.error, isNull);
    expect(model.fromCache, isTrue);
    expect(model.items, hasLength(1));
  });
}
