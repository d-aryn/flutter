import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/user1_json.dart';

void main() {
  final user1 = jsonDecode(user1Json) as Map<String, dynamic>;

  group('User.fromJson', () {
    test('user 1 parses: name, city, lat as a double', () {
      final u = User.fromJson(user1);
      expect(u.name, 'Leanne Graham');
      expect(u.address.city, 'Gwenborough');
      expect(u.address.geo.lat, -37.3159);
      expect(u.address.geo.lat, isA<double>());
    });

    test('"id": "1" (a String) → TypeError: the cast is a claim', () {
      final broken = {...user1, 'id': '1'};
      expect(() => User.fromJson(broken), throwsA(isA<TypeError>()));
    });
  });

  test('lat as a number → TypeError in Geo.fromJson (the planted bug)', () {
    final json = {'lat': -37.3159, 'lng': '81.1496'};
    expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
  });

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
