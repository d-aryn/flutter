import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/book_cache.dart';
import 'package:reading_tracker/features/catalogue/book_subject.dart';
import 'package:reading_tracker/features/catalogue/http_book_repository.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('catalogue'));
  tearDown(() => dir.deleteSync(recursive: true));

  final body = jsonEncode({
    'docs': [
      {
        'key': '/works/OL1W',
        'title': 'Dune',
        'author_name': ['Frank Herbert'],
      },
    ],
  });

  HttpBookRepository repo(MockClientHandler h) => HttpBookRepository(
    ApiClient(MockClient(h), host: 'openlibrary.org'),
    BookCache(directory: () async => dir),
    clock: () => DateTime(2026, 11, 26, 12),
  );

  test('the search runs on the server: q, subject, fields, limit', () async {
    late Uri seen;
    final r = await repo((req) async {
      seen = req.url;
      return http.Response(body, 200);
    }).search(query: ' dune ', subject: BookSubject.scienceFiction);

    expect(seen.path, '/search.json');
    expect(seen.queryParameters['q'], 'dune');
    expect(seen.queryParameters['subject'], 'science_fiction');
    expect(seen.queryParameters['limit'], '30');
    expect(r.items.single.title, 'Dune');
    expect(r.fromCache, isFalse);
  });

  test(
    'offline → the last good list, flagged with when it was saved',
    () async {
      var online = true;
      final books = repo((_) async {
        if (!online) throw const SocketException('offline');
        return http.Response(body, 200);
      });
      await books.search(query: '', subject: BookSubject.fantasy);

      online = false;
      final r = await books.search(query: '', subject: BookSubject.fantasy);
      expect(r.fromCache, isTrue);
      expect(r.savedAt, DateTime(2026, 11, 26, 12));
      expect(r.items.single.title, 'Dune');
    },
  );

  test('offline with nothing saved → NoConnectionException goes on', () {
    final books = repo((_) => throw const SocketException('offline'));
    expect(
      books.search(query: '', subject: BookSubject.fantasy),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('a wrong type → BadResponseException naming resource and field', () {
    final books = repo(
      (_) async =>
          http.Response('{"docs":[{"key":"/works/OL1W","title":7}]}', 200),
    );
    expect(
      books.search(query: '', subject: BookSubject.fantasy),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'detail',
          allOf(contains('search.json'), contains('"title"')),
        ),
      ),
    );
  });
}
