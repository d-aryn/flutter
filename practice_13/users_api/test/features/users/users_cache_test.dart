import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fixtures/user1_json.dart';

late Directory tmp;

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  setUp(() => tmp = Directory.systemTemp.createTempSync('users_cache'));
  tearDown(() => tmp.deleteSync(recursive: true));

  test('UsersCache: null before save, round trip after', () async {
    final cache = UsersCache(directory: () async => tmp);
    expect(await cache.load(), isNull);
    final u = User.fromJson(user1);
    await cache.save([u]);
    final back = await cache.load();
    expect(back, [u]);
    expect(back?.single.toJson(), u.toJson());
  });
}
