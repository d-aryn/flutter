import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';

void main() {
  final row = {
    'id': '1',
    'title': 'Dune',
    'status': 'reading',
    'pagesRead': 10,
    'totalPages': 604,
    'startedOn': '2026-10-01T00:00:00.000',
  };
  final draft = ShelfEntry(
    title: 'Dune',
    totalPages: 604,
    startedOn: DateTime(2026, 10, 1),
  );

  HttpShelfRepository repo(MockClientHandler h) => HttpShelfRepository(
    ApiClient(MockClient(h), host: 'x.mockapi.io'),
    path: '/api/v1/shelf',
  );

  test('create: POST without an id, JSON, expects 201', () async {
    late http.Request seen;
    final saved = await repo((r) async {
      seen = r;
      return http.Response(jsonEncode(row), 201);
    }).create(draft);

    expect(seen.method, 'POST');
    expect(seen.url.toString(), 'https://x.mockapi.io/api/v1/shelf');
    expect(seen.headers['Content-Type'], startsWith('application/json'));
    expect((jsonDecode(seen.body) as Map).containsKey('id'), isFalse);
    expect(saved.id, '1');
  });

  test('create answered with 200 instead of 201 → BadResponseException', () {
    expect(
      repo((_) async => http.Response(jsonEncode(row), 200)).create(draft),
      throwsA(isA<BadResponseException>()),
    );
  });

  test(
    'update: PUT to /shelf/{id}; delete: DELETE accepts 200 and 204',
    () async {
      final methods = <String>[];
      final r = repo((req) async {
        methods.add('${req.method} ${req.url.path}');
        return req.method == 'DELETE'
            ? http.Response('', 204)
            : http.Response(jsonEncode(row), 200);
      });
      await r.update(ShelfEntry.fromJson(row));
      await r.delete('1');
      expect(methods, ['PUT /api/v1/shelf/1', 'DELETE /api/v1/shelf/1']);
    },
  );

  test('a wrong field type → BadResponseException naming shelf and field', () {
    final bad = [
      {...row, 'totalPages': 'many'},
    ];
    expect(
      repo((_) async => http.Response(jsonEncode(bad), 200)).getAll(),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(startsWith('shelf'), contains('totalPages')),
        ),
      ),
    );
  });

  test('404 on getById → NotFoundException', () {
    expect(
      repo((_) async => http.Response('"Not found"', 404)).getById('99'),
      throwsA(isA<NotFoundException>()),
    );
  });
}
