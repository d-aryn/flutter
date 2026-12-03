import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../fakes/fake_secure_store.dart';
import '../../fakes/mock_repository.dart';
import '../../fixtures/user1_json.dart';

late Directory tmp;

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  setUp(() => tmp = Directory.systemTemp.createTempSync('users_cache'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('getAll builds Uri.https and parses a list', () async {
    final repo = repoWith(dir: tmp, (req) async {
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
    final repo = repoWith(dir: tmp, (req) async {
      seen.add(req.headers['Authorization']);
      return http.Response(jsonEncode([user1]), 200);
    }, store: store);
    await repo.getAll();
    store.token = 'tok_42';
    await repo.getAll();
    expect(seen, [null, 'Bearer tok_42']);
  });
}
