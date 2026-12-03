import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/users_model.dart';

import '../../fakes/fake_user_repository.dart';
import '../../fakes/mock_repository.dart';
import '../../fixtures/user1_json.dart';

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  group('UsersModel.load', () {
    test('items from the repository', () async {
      final model = UsersModel(FakeUserRepository()); // arrange
      await model.load(); // act
      expect(model.items, hasLength(2)); // assert
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('NoConnection sets error', () async {
      final model = UsersModel(FakeUserRepository(fail: true)); // arrange
      await model.load(); // act
      expect(model.error, isA<NoConnectionException>()); // assert
      expect(model.loading, isFalse);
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
