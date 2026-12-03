import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/user1_json.dart';

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  test('fromJson / toJson round-trip', () {
    final u = User.fromJson(user1);
    expect(u.address.geo.lat, -37.3159);
    expect(u.company.name, 'Romaguera-Crona');
    expect(u.phoneDigits, '17707368031');
    final again = User.fromJson(u.toJson());
    expect(again, u);
    expect(again.toJson(), u.toJson());
  });
}
