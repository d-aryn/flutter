import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'core/api/api_exception.dart';
import 'features/users/user.dart';
import 'features/users/user_repository.dart';

/// Level 2: user 1 exactly as GET /users/1 returned it.
const user1Json = r'''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {
      "lat": "-37.3159",
      "lng": "81.1496"
    }
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {
    "name": "Romaguera-Crona",
    "catchPhrase": "Multi-layered client-server neural-net",
    "bs": "harness real-time e-markets"
  }
}
''';

void checkModel() {
  final user = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
  debugPrint('L2 parsed: $user, phoneDigits=${user.phoneDigits}');
  final again = User.fromJson(user.toJson());
  debugPrint('L2 round-trip equal: ${again == user}');
}

/// Level 3: run against the real server before runApp.
Future<void> checkRepository(UserRepository repo) async {
  try {
    final all = await repo.getAll();
    debugPrint(
      'L3 getAll: ${all.items.length} users (cache: ${all.fromCache})',
    );
    for (final u in all.items) {
      debugPrint('  ${u.name}');
    }
  } on ApiException catch (e) {
    debugPrint('L3 getAll failed: $e');
  }

  try {
    await repo.getById(999);
  } on NotFoundException {
    debugPrint('L3 getById(999): not found');
  } on ApiException catch (e) {
    debugPrint('L3 getById(999) failed differently: $e');
  }

  try {
    final draft = User.fromJson(jsonDecode(user1Json) as Map<String, dynamic>);
    final created = await repo.create(draft);
    debugPrint('L3 create: server assigned id ${created.id}');
  } on ApiException catch (e) {
    debugPrint('L3 create failed: $e');
  }
}
