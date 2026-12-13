import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/book.dart';

void main() {
  final valid = <String, dynamic>{
    'key': '/works/OL893414W',
    'title': 'Dune',
    'author_name': ['Frank Herbert'],
    'first_publish_year': 1965,
    'cover_i': 11481354,
    'edition_count': 155,
    'number_of_pages_median': 604,
    'ratings_average': 4, // an int where a double is expected
  };

  test('fromJson reads a valid doc; num → int / double', () {
    final b = Book.fromJson(valid);
    expect(b.id, 'OL893414W');
    expect(b.author, 'Frank Herbert');
    expect(b.pages, 604);
    expect(b.rating, 4.0);
    expect(
      b.coverUrl().toString(),
      'https://covers.openlibrary.org/b/id/11481354-M.jpg',
    );
  });

  test('missing optional fields are null, not a crash', () {
    final b = Book.fromJson({'key': '/works/OL1W', 'title': 'X'});
    expect(b.authors, isEmpty);
    expect(b.author, 'Unknown author');
    expect(b.coverUrl(), isNull);
    expect(b.rating, isNull);
  });

  test('a wrong type is a FormatException naming the field', () {
    expect(
      () => Book.fromJson({...valid, 'edition_count': '155'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('edition_count'),
        ),
      ),
    );
  });

  test('toJson → fromJson round-trips', () {
    final b = Book.fromJson(valid);
    expect(Book.fromJson(b.toJson()).toJson(), b.toJson());
  });
}
