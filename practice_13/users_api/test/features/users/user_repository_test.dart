import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fakes/empty_users_cache.dart';
import '../../fakes/mock_repository.dart';
import '../../fixtures/user1_json.dart';

late Directory tmp;

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  setUp(() => tmp = Directory.systemTemp.createTempSync('users_cache'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('offline: saved list with fromCache; nothing saved → rethrow', () async {
    var online = true;
    final repo = repoWith(dir: tmp, (_) async {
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
      repoWith(dir: tmp, (_) async => http.Response('', 503)).getAll(),
      throwsA(isA<ServerException>()),
    );
  });

  test('404 → NotFoundException (status checked before body)', () {
    final repo = repoWith(dir: tmp, (_) async => http.Response('{}', 404));
    expect(repo.getById(999), throwsA(isA<NotFoundException>()));
  });

  test('401 / 5xx map to their exceptions', () {
    expect(
      repoWith(dir: tmp, (_) async => http.Response('', 401)).getAll(),
      throwsA(isA<UnauthorizedException>()),
    );
    expect(
      repoWith(dir: tmp, (_) async => http.Response('', 503)).getAll(),
      throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
    );
  });

  test('bad JSON and bad casts → BadResponseException', () {
    expect(
      repoWith(dir: tmp, (_) async => http.Response('<html>', 200)).getAll(),
      throwsA(isA<BadResponseException>()),
    );
    final broken = {...user1, 'id': '1'};
    expect(
      repoWith(
        dir: tmp,
        (_) async => http.Response(jsonEncode(broken), 200),
      ).getById(1),
      throwsA(isA<BadResponseException>()),
    );
  });

  test('SocketException and timeout → NoConnectionException', () {
    expect(
      repoWith(
        dir: tmp,
        (_) => throw const SocketException('no route'),
      ).getAll(),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('timeout after 10 s → NoConnectionException', () {
    fakeAsync((async) {
      final repo = repoWith(
        dir: tmp,
        (_) => Completer<http.Response>().future,
        cache: EmptyUsersCache(),
      );
      Object? error;
      repo.getAll().then<void>((_) {}, onError: (Object e) => error = e);
      async.elapse(const Duration(seconds: 9));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<NoConnectionException>());
    });
  });
}
