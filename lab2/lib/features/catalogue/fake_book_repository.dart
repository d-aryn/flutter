import 'dart:async';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_detail.dart';
import 'book_link.dart';
import 'book_list.dart';
import 'book_repository.dart';
import 'book_subject.dart';

/// Deterministic and offline: the same books every run, no covers (no
/// network images), and it fails on demand — set [failWith].
class FakeBookRepository implements BookRepository {
  FakeBookRepository({this.delay = const Duration(milliseconds: 300)});

  final Duration delay;

  /// The next calls throw this until it is set back to null.
  ApiException? failWith;

  /// How many requests were made — tests count them.
  int calls = 0;

  static const _books = <(BookSubject, Book)>[
    (
      BookSubject.fantasy,
      Book(
        id: 'OL27448W',
        title: 'The Lord of the Rings',
        authors: ['J.R.R. Tolkien'],
        firstPublishYear: 1954,
        editionCount: 250,
        pages: 1193,
        rating: 4.5,
      ),
    ),
    (
      BookSubject.fantasy,
      Book(
        id: 'OL82563W',
        title: "Harry Potter and the Philosopher's Stone",
        authors: ['J. K. Rowling'],
        firstPublishYear: 1997,
        editionCount: 400,
        pages: 223,
        rating: 4.2,
      ),
    ),
    (
      BookSubject.fantasy,
      Book(
        id: 'OL81602W',
        title: 'The Eyes of the Dragon',
        authors: ['Stephen King'],
        firstPublishYear: 1984,
        editionCount: 65,
        pages: 382,
        rating: 4.3,
      ),
    ),
    (
      BookSubject.scienceFiction,
      Book(
        id: 'OL893414W',
        title: 'Dune',
        authors: ['Frank Herbert'],
        firstPublishYear: 1965,
        editionCount: 155,
        pages: 604,
        rating: 4.3,
      ),
    ),
    (
      BookSubject.scienceFiction,
      Book(
        id: 'OL17610507W',
        title: "Death's End",
        authors: ['Liu Cixin'],
        firstPublishYear: 2010,
        editionCount: 30,
        pages: 604,
      ),
    ),
    (
      BookSubject.mystery,
      Book(
        id: 'OL471576W',
        title: 'Murder on the Orient Express',
        authors: ['Agatha Christie'],
        firstPublishYear: 1934,
        editionCount: 300,
        pages: 256,
        rating: 4.1,
      ),
    ),
    (
      BookSubject.romance,
      Book(
        id: 'OL66554W',
        title: 'Pride and Prejudice',
        authors: ['Jane Austen'],
        firstPublishYear: 1813,
        editionCount: 900,
        pages: 432,
        rating: 4.2,
      ),
    ),
    (
      BookSubject.history,
      Book(
        id: 'OL17930368W',
        title: 'Sapiens',
        authors: ['Yuval Noah Harari'],
        firstPublishYear: 2011,
        editionCount: 90,
        pages: 443,
        rating: 4.4,
      ),
    ),
  ];

  Future<void> _wait() async {
    calls++;
    await Future<void>.delayed(delay);
    if (failWith case final e?) throw e;
  }

  @override
  Future<BookList> search({
    required String query,
    required BookSubject subject,
  }) async {
    await _wait();
    final q = query.trim().toLowerCase();
    return BookList([
      for (final (s, b) in _books)
        if (s == subject && (q.isEmpty || b.title.toLowerCase().contains(q))) b,
    ]);
  }

  @override
  Future<BookDetail> getById(String id) async {
    await _wait();
    for (final (_, b) in _books) {
      if (b.id == id) {
        return BookDetail(
          id: b.id,
          title: b.title,
          description: '${b.title} by ${b.author} — a fake description.',
          subjects: const ['Fiction', 'Classics'],
          links: [
            BookLink(
              title: 'Wikipedia',
              url:
                  'https://en.wikipedia.org/wiki/${Uri.encodeComponent(b.title)}',
            ),
          ],
          created: DateTime.utc(2009, 12, 9),
        );
      }
    }
    throw NotFoundException('works/$id');
  }
}
