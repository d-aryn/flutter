import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';

import '../../fakes/fake_user_repository.dart';
import '../../fakes/fake_users_cache.dart';
import '../../fakes/mock_repository.dart';
import '../../fixtures/user1_json.dart';

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  group('status → exception', () {
    test('404 → NotFoundException', () async {
      final repo = repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );
      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));
      await expectLater(
        repo.getById(1),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 500)),
      );
    });

    test('SocketException → NoConnectionException', () async {
      final repo = repoWith((_) => throw const SocketException('down'));
      await expectLater(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    test('401 → UnauthorizedException', () async {
      final repo = repoWith((_) async => http.Response('', 401));
      await expectLater(repo.getAll(), throwsA(isA<UnauthorizedException>()));
    });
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
    final cache = FakeUsersCache([User.fromJson(user1)]);
    final repo = repoWith((_) async => http.Response('', 503), cache: cache);
    await expectLater(repo.getAll(), throwsA(isA<ServerException>()));
  });

  test('bad JSON and bad casts → BadResponseException', () async {
    await expectLater(
      repoWith((_) async => http.Response('<html>', 200)).getAll(),
      throwsA(isA<BadResponseException>()),
    );
    final broken = {...user1, 'id': '1'};
    await expectLater(
      repoWith((_) async => http.Response(jsonEncode(broken), 200)).getById(1),
      throwsA(isA<BadResponseException>()),
    );
  });

  group('lat as a number (the planted bug) → BadResponseException', () {
    final planted = {
      ...user1,
      'address': {
        ...user1['address'] as Map<String, dynamic>,
        'geo': {'lat': -37.3159, 'lng': '81.1496'},
      },
    };

    test('HttpUserRepository', () async {
      final repo = repoWith(
        (_) async => http.Response(jsonEncode([planted]), 200),
      );
      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });

    test('FakeUserRepository', () async {
      final repo = FakeUserRepository(json: [planted]);
      await expectLater(repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });

  test('timeout after 10 s → NoConnectionException', () {
    fakeAsync((async) {
      final repo = repoWith((_) => Completer<http.Response>().future);
      Object? error;
      repo.getAll().then<void>((_) {}, onError: (Object e) => error = e);
      async.elapse(const Duration(seconds: 9));
      expect(error, isNull);
      async.elapse(const Duration(seconds: 2));
      expect(error, isA<NoConnectionException>());
    });
  });
}
